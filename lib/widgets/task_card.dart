import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../services/api.dart';
import '../style.dart';
import 'comments_dialog.dart';

class TaskCard extends StatelessWidget {
  const TaskCard(
    this.task, {
    super.key,
    required this.admin,
    required this.onEdit,
    required this.onMove,
    required this.onActive,
    required this.editable,
    required this.onShare,
    this.sharedWith,
    required this.onHistory,
  });
  final Task task;
  final bool admin, editable;
  final String? sharedWith;
  final VoidCallback onEdit, onShare, onHistory;
  final ValueChanged<int> onMove, onActive;

  Widget line(String text, [Color? color]) => Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Text(
      text,
      style: TextStyle(fontSize: 12, color: color ?? AppColor.textMuted),
    ),
  );

  Widget menu() => PopupMenuButton<int>(
    padding: EdgeInsets.zero,
    // 1 to 5 move, 0 delete, -2 share, -3 history
    onSelected: (v) => v == -3
        ? onHistory()
        : v == -2
        ? onShare()
        : v == 0
        ? onActive(0)
        : onMove(v),
    itemBuilder: (_) => [
      for (final s in statuses.entries)
        PopupMenuItem(value: s.key, child: Text('Move to ${s.value}')),
      if (admin || task.assignedTo == Api.uid) ...const [
        PopupMenuItem(value: -2, child: Text('Share')),
        PopupMenuItem(value: -3, child: Text('Edit history')),
      ],
      if (admin) const PopupMenuItem(value: 0, child: Text('Delete')),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final card = Card(
      color: AppColor.inputfill,
      child: InkWell(
        onTap: editable ? onEdit : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    line(task.owner),
                    line('Assigned: ${task.date}'),
                    if (task.due != null)
                      line(
                        'Due: ${task.due}${task.overdue ? ' (overdue)' : ''}',
                        task.overdue ? Colors.redAccent : null,
                      ),
                    if (task.completed != null)
                      line('Done on: ${task.completed}'),
                    if (sharedWith != null) line('Shared with: $sharedWith'),
                    line('Activity: ${task.active}'),
                  ],
                ),
              ),
              // Menu on top, comments below, centred on the right side.
              SizedBox(
                width: 48,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    editable
                        ? menu()
                        : const Tooltip(
                            message: 'View only',
                            child: Icon(Icons.visibility),
                          ),
                    IconButton(
                      tooltip: 'Comments',
                      icon: const Icon(Icons.comment_outlined),
                      onPressed: () =>
                          commentsDialog(context, task.id, task.title, admin),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!editable) return card;
    return LongPressDraggable<Task>(
      data: task,
      feedback: SizedBox(width: 260, child: card),
      child: card,
    );
  }
}
