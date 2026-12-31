import 'package:material_ui/material_ui.dart';

import '../services/api.dart';

Future<void> historyDialog(BuildContext context, int taskId) => showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Edit history'),
    content: SizedBox(
      width: 420,
      height: 360,
      child: FutureBuilder<List<dynamic>>(
        future: Api.history(taskId),
        builder: (context, snap) {
          if (snap.hasError) return Text('${snap.error}');
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.data!.isEmpty) return const Text('No edits yet.');
          return ListView(
            children: [
              for (final h in snap.data!)
                ListTile(
                  title: Text('${h['name']}: ${h['changes']}'),
                  subtitle: Text(
                    DateTime.parse(h['changed_at'])
                        .toLocal()
                        .toString()
                        .substring(0, 16),
                  ),
                ),
            ],
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  ),
);
