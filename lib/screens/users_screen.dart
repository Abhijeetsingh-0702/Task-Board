import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../services/api.dart';
import '../theme.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});
  @override
  State<UsersScreen> createState() => _UsersState();
}

class _UsersState extends State<UsersScreen> {
  List<Map<String, dynamic>> users = [];
  List<Task> tasks = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  void showError(Object e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> load() async {
    try {
      final u = await Api.users();
      final t = await Api.tasks();
      if (mounted) {
        setState(() {
          users = u
              .where((x) => x['role'] == 2 && x['removed'] != true)
              .toList();
          tasks = t;
        });
      }
    } catch (e) {
      showError(e);
    }
  }

  Future<void> remove(Map<String, dynamic> user) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${user['name']}?'),
        content: const Text('They lose access. Their tasks stay on the board.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await Api.removeUser(user['id']);
      await load();
    } catch (e) {
      showError(e);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Users'),
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: brandGradient),
      ),
    ),
    body: users.isEmpty
        ? const Center(child: Text('No users yet. Add one from the board.'))
        : ListView(children: [for (final u in users) userTile(u)]),
  );

  Widget userTile(Map<String, dynamic> u) {
    final mine = tasks
        .where((t) => t.assignedTo == u['id'] && t.active == 1)
        .toList();
    int count(int s) => mine.where((t) => t.status == s).length;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: ExpansionTile(
        leading: IconButton(
          onPressed: () => remove(u),
          tooltip: 'Remove user',
          icon: const Icon(Icons.person_remove),
        ),
        title: Text(u['name']),
        subtitle: Text(
          '${mine.length} tasks, ${count(2)} in progress, ${count(5)} done',
        ),
        children: [
          for (final t in mine)
            ListTile(
              title: Text(t.title),
              subtitle: Text('${statuses[t.status]}, ${t.date}'),
            ),
        ],
      ),
    );
  }
}
