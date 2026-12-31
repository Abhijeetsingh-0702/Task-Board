import 'package:material_ui/material_ui.dart';
import '../services/api.dart';
import '../style.dart';

Future<void> commentsDialog(
        BuildContext context, int taskId, String title, bool admin) =>
    showDialog(context: context, builder: (_) => _Comments(taskId, title, admin));

class _Comments extends StatefulWidget {
  const _Comments(this.taskId, this.title, this.admin);
  final int taskId;
  final String title;
  final bool admin;
  @override
  State<_Comments> createState() => _CommentsState();
}

class _CommentsState extends State<_Comments> {
  final input = TextEditingController(), editor = TextEditingController();
  List<dynamic>? comments;
  int? editing;
  String? error;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    act();
  }

  /// Runs an action, then reloads the comments. Returns true if it worked.
  Future<bool> act([Future<void> Function()? action]) async {
    if (busy) return false;
    setState(() => busy = true);
    var ok = false;
    try {
      await action?.call();
      final rows = await Api.comments(widget.taskId);
      comments = rows;
      error = null;
      ok = true;
    } catch (e) {
      error = '$e';
    }
    if (mounted) setState(() => busy = false);
    return ok;
  }

  Future<void> post() async {
    final text = input.text.trim();
    if (text.isEmpty) return;
    if (await act(() => Api.addComment(widget.taskId, text))) input.clear();
  }

  Future<void> save(int id) async {
    final text = editor.text.trim();
    if (text.isEmpty) return;
    if (await act(() => Api.editComment(id, text)) && mounted) {
      setState(() => editing = null);
    }
  }

  Future<void> delete(int id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this comment?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) await act(() => Api.deleteComment(id));
  }

  String ago(String value) {
    final d = DateTime.now().difference(DateTime.parse(value));
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }

  Widget avatar(String name) => CircleAvatar(
        radius: 18,
        backgroundColor: Colors.primaries[name.hashCode % Colors.primaries.length].shade800,
        foregroundColor: Colors.white,
        child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
      );

  Widget tile(dynamic c) {
    final id = c['id'] as int;
    final mine = c['user_id'] == Api.uid;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        avatar(c['author']),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                '${c['author']}  •  ${ago(c['created_at'])}'
                '${c['edited_at'] == null ? '' : ' (edited)'}',
                style: const TextStyle(fontSize: 12, color: AppColor.textMuted)),
            const SizedBox(height: 4),
            if (editing == id) ...[
              TextField(controller: editor, autofocus: true, maxLines: null, maxLength: 1000),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                TextButton(
                    onPressed: () => setState(() => editing = null),
                    child: const Text('Cancel')),
                FilledButton(onPressed: () => save(id), child: const Text('Save')),
              ]),
            ] else
              Text(c['body']),
          ]),
        ),
        if (editing != id && (mine || widget.admin))
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete') {
                delete(id);
              } else {
                editor.text = c['body'];
                setState(() => editing = id);
              }
            },
            itemBuilder: (_) => [
              if (mine) const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: AppColor.bg6,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(widget.title,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                    onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ]),
              Text('${comments?.length ?? 0} Comments',
                  style: const TextStyle(color: AppColor.primaryButton)),
              const SizedBox(height: 16),
              Row(children: [
                avatar('Y'),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: input,
                    onSubmitted: (_) => post(),
                    decoration: InputDecoration(
                        hintText: 'Add a comment…',
                        suffixIcon: IconButton(
                            onPressed: busy ? null : post, icon: const Icon(Icons.send))),
                  ),
                ),
              ]),
              if (busy) const LinearProgressIndicator(),
              if (error != null) Text(error!, maxLines: 3),
              const Divider(height: 24),
              Expanded(
                child: comments?.isEmpty ?? false
                    ? const Center(child: Text('No comments yet. Start the conversation.'))
                    : ListView(children: [
                        for (final c in (comments ?? []).reversed) tile(c)
                      ]),
              ),
            ]),
          ),
        ),
      );
}
