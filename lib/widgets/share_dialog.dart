import 'package:material_ui/material_ui.dart';

/// Returns [email, access], or null if cancelled.
Future<List<String>?> shareDialog(BuildContext context) {
  final email = TextEditingController();
  var access = 'view';
  return showDialog<List<String>>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Share task'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: email,
            decoration: const InputDecoration(labelText: 'User email'),
          ),
          DropdownButtonFormField<String>(
            initialValue: access,
            decoration: const InputDecoration(labelText: 'Access'),
            items: const [
              DropdownMenuItem(value: 'view', child: Text('Viewer')),
              DropdownMenuItem(value: 'edit', child: Text('Editor')),
              DropdownMenuItem(value: 'remove', child: Text('Remove access')),
            ],
            onChanged: (v) => access = v!,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, [email.text.trim(), access]),
          child: const Text('Share'),
        ),
      ],
    ),
  );
}
