import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskboard_2/models/task.dart';
import 'package:taskboard_2/widgets/task_dialog.dart';

void main() {
  testWidgets('task fields stay separated on a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final task = Task.fromMap({
      'id': 1,
      'title': 'A task with a longer title',
      'description': 'Description',
      'status': 3,
      'assigned_to': 'user-1',
      'profiles': {'name': 'A user with a long display name'},
      'task_date': '2026-12-30',
      'completed_at': null,
      'is_active': 1,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => taskDialog(
                context,
                task: task,
                admin: true,
                users: [
                  {
                    'id': 'user-1',
                    'name': 'A user with a long display name',
                    'removed': false,
                  },
                ],
              ),
              child: const Text('Open task'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open task'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Assign to'), findsOneWidget);
  });
}
