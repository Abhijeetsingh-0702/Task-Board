import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../services/api.dart';

/// Returns the fields to save, or null if cancelled.
Future<Map<String, dynamic>?> taskDialog(
  BuildContext context, {
  Task? task,
  required bool admin,
  required List<Map<String, dynamic>> users,
}) {
  final title = TextEditingController(text: task?.title);
  final desc = TextEditingController(text: task?.description);
  var status = task?.status ?? 1;
  var owner = task?.assignedTo ?? Api.uid;
  var date = task?.date ?? day(DateTime.now());
  var due = task?.due;
  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, set) => AlertDialog(
        title: Text(task == null ? 'New task' : 'Edit task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: desc,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              DropdownButtonFormField<int>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final s in statuses.entries)
                    DropdownMenuItem(value: s.key, child: Text(s.value)),
                ],
                onChanged: (v) => status = v!,
              ),
              if (admin)
                DropdownButtonFormField<String>(
                  initialValue: owner,
                  decoration: InputDecoration(
                    labelText: 'Assign to',
                    helperText: users.length < 2 ? 'Add a user first' : null,
                  ),
                  items: [
                    for (final u in users.where(
                      (u) =>
                          u['removed'] != true || u['id'] == task?.assignedTo,
                    ))
                      DropdownMenuItem(
                        value: u['id'] as String,
                        child: Text(u['name']),
                      ),
                  ],
                  onChanged: (v) => owner = v!,
                ),
              TextButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: DateTime.parse(date),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2035),
                  );
                  if (d != null) set(() => date = day(d));
                },
                child: Text('Assigned date: $date'),
              ),
              TextButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: DateTime.parse(due ?? date),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2035),
                  );
                  if (d != null) set(() => due = day(d));
                },
                child: Text('Due date: ${due ?? 'not set'}'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (title.text.trim().isEmpty) return;
              Navigator.pop(context, {
                'title': title.text.trim(),
                'description': desc.text.trim(),
                'status': status,
                'assigned_to': owner,
                'task_date': date,
                'due_date': due,
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
