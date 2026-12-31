import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskboard_2/models/task.dart';
import 'package:taskboard_2/widgets/task_card.dart';

void main() {
  testWidgets('task-card controls stack below the title without overflow', (
    tester,
  ) async {
    final task = Task.fromMap({
      'id': 1,
      'title': 'A task title',
      'description': 'Description',
      'status': 1,
      'assigned_to': 'user-1',
      'profiles': {'name': 'Assignee'},
      'task_date': '2026-12-30',
      'completed_at': null,
      'is_active': 1,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 264,
              child: TaskCard(
                task,
                admin: true,
                editable: true,
                onEdit: () {},
                onMove: (_) {},
                onActive: (_) {},
                onShare: () {},
                onHistory: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    final menuTop = tester.getTopLeft(find.byIcon(Icons.more_vert)).dy;
    final commentsTop = tester
        .getTopLeft(find.byIcon(Icons.comment_outlined))
        .dy;
    expect(commentsTop, greaterThan(menuTop));
  });
}
