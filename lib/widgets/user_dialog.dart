import 'package:material_ui/material_ui.dart';

Future<List<String>?> userDialog(BuildContext context) {
  final fields = List.generate(3, (_) => TextEditingController());
  const labels = ['Name', 'Email', 'Password (6+ characters)'];
  return showDialog<List<String>>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('New user'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            TextField(
              controller: fields[i],
              obscureText: i == 2,
              decoration: InputDecoration(labelText: labels[i]),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, [for (final f in fields) f.text.trim()]),
          child: const Text('Create user'),
        ),
      ],
    ),
  );
}
