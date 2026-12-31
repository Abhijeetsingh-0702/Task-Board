import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../services/api.dart';
import '../style.dart';
import '../theme.dart';
import '../widgets/history_dialog.dart';
import '../widgets/share_dialog.dart';
import '../widgets/task_card.dart';
import '../widgets/task_dialog.dart';
import '../widgets/user_dialog.dart';
import 'users_screen.dart';

class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});
  @override
  State<BoardScreen> createState() => _BoardState();
}

class _BoardState extends State<BoardScreen> {
  List<Task> tasks = [];
  List<Map<String, dynamic>> users = [];
  String name = '';
  DateTimeRange? assigned, dueRange;
  String work = 'All';
  Set<int> edits = {};
  Map<int, String> shared = {};

  bool get admin => users.any((u) => u['id'] == Api.uid && u['role'] == 1);

  @override
  void initState() {
    super.initState();
    run();
  }

  /// Runs an action, then reloads the board.
  Future<void> run([Future<void> Function()? action]) async {
    try {
      await action?.call();
      final u = await Api.users();
      final t = await Api.tasks();
      final e = await Api.editable();
      final s = await Api.sharedWith();
      if (mounted) {
        setState(() {
          users = u;
          tasks = t;
          edits = e;
          shared = s;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> edit([Task? task]) async {
    final data = await taskDialog(
      context,
      task: task,
      admin: admin,
      users: users,
    );
    if (data == null) return;
    await run(
      () => task == null ? Api.createTask(data) : Api.updateTask(task.id, data),
    );
  }

  Future<void> share(Task task) async {
    final f = await shareDialog(context);
    if (f != null) await run(() => Api.share(task.id, f[0], f[1]));
  }

  Future<void> addUser() async {
    final f = await userDialog(context);
    if (f != null) await run(() => Api.createUser(f[0], f[1], f[2]));
  }

  bool within(String? date, DateTimeRange? range) =>
      range == null ||
      (date != null &&
          date.compareTo(day(range.start)) >= 0 &&
          date.compareTo(day(range.end)) <= 0);

  Widget rangeFilter(
    String label,
    DateTimeRange? value,
    ValueChanged<DateTimeRange?> onChanged,
  ) => InputChip(
    avatar: const Icon(Icons.date_range, size: 18),
    label: Text(
      value == null
          ? label
          : '$label: ${day(value.start)} to ${day(value.end)}',
    ),
    onPressed: () async {
      final r = await showDateRangePicker(
        context: context,
        initialDateRange: value,
        firstDate: DateTime(2025),
        lastDate: DateTime(2035),
      );
      if (r != null) onChanged(r);
    },
    onDeleted: value == null ? null : () => onChanged(null),
  );

  @override
  Widget build(BuildContext context) {
    final shown = tasks
        .where(
          (t) =>
              t.active == 1 &&
              t.owner.toLowerCase().contains(name.toLowerCase()) &&
              within(t.date, assigned) &&
              within(t.due, dueRange) &&
              (work == 'All' ||
                  (work == 'Done' && t.status == 5) ||
                  (work == 'Not done' && t.status != 5) ||
                  (work == 'Overdue' && t.overdue)),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: brandGradient),
        ),
        title: Row(
          children: [
            Image.asset('assets/logo.webp', height: 36),
            const SizedBox(width: 10),
            Text(admin ? 'All tasks' : 'My tasks'),
          ],
        ),
        actions: [
          if (admin)
            IconButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UsersScreen()),
                );
                await run();
              },
              tooltip: 'Users',
              icon: const Icon(Icons.group),
            ),
          if (admin)
            IconButton(
              onPressed: addUser,
              tooltip: 'Add user',
              icon: const Icon(Icons.person_add),
            ),
          IconButton(
            onPressed: run,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: Api.logout,
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: edit,
        child: const Icon(Icons.add),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: pageGradient),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Filter by name',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => name = v),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  rangeFilter(
                    'Assigned date',
                    assigned,
                    (r) => setState(() => assigned = r),
                  ),
                  rangeFilter(
                    'Due date',
                    dueRange,
                    (r) => setState(() => dueRange = r),
                  ),
                  for (final w in ['All', 'Done', 'Not done', 'Overdue'])
                    ChoiceChip(
                      label: Text(w),
                      selected: work == w,
                      onSelected: (_) => setState(() => work = w),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final s in statuses.entries)
                    column(s.key, s.value, shown),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget column(int key, String label, List<Task> shown) {
    final list = shown.where((t) => t.status == key).toList();
    return DragTarget<Task>(
      onAcceptWithDetails: (d) =>
          run(() => Api.updateTask(d.data.id, {'status': key})),
      builder: (context, _, _) => Container(
        width: 280,
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColor.bg1.withAlpha(20),
          border: Border.all(color: AppColor.bg1.withAlpha(45)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: columnGradients[key]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$label (${list.where((t) => t.active == 1).length})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final t in list)
                    TaskCard(
                      t,
                      admin: admin,
                      onEdit: () => edit(t),
                      editable:
                          admin ||
                          t.assignedTo == Api.uid ||
                          edits.contains(t.id),
                      onShare: () => share(t),
                      sharedWith: shared[t.id],
                      onHistory: () => historyDialog(context, t.id),
                      onMove: (v) =>
                          run(() => Api.updateTask(t.id, {'status': v})),
                      onActive: (v) => run(
                        () => v == 0
                            ? Api.deleteTask(t.id)
                            : Api.updateTask(t.id, {'is_active': 1}),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
