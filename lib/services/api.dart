import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';
import '../models/task.dart';

/// All data access goes through the supabase_flutter client.
class Api {
  static SupabaseClient get db => Supabase.instance.client;
  static String get uid => db.auth.currentUser!.id;

  static Future<void> login(String email, String password) =>
      db.auth.signInWithPassword(email: email, password: password);
  static Future<void> logout() => db.auth.signOut();

  static Future<List<Map<String, dynamic>>> users() =>
      db.from('profiles').select().order('name', ascending: true);

  static Future<List<Task>> tasks() async {
    final rows = await db
        .from('tasks')
        .select('*, profiles!assigned_to(name)')
        .order('task_date', ascending: true);
    return rows.map(Task.fromMap).toList();
  }

  static Future<void> createTask(Map<String, dynamic> data) =>
      db.from('tasks').insert(data);
  static Future<void> updateTask(int id, Map<String, dynamic> data) =>
      db.from('tasks').update(data).eq('id', id);
  static Future<void> deleteTask(int id) => updateTask(id, {'is_active': 0});

  // Sharing and history
  static Future<Set<int>> editable() async {
    final rows = await db
        .from('task_shares')
        .select('task_id')
        .eq('user_id', uid)
        .eq('can_edit', true);
    return {for (final r in rows) r['task_id'] as int};
  }

  static Future<Map<int, String>> sharedWith() async {
    final List<dynamic> rows = await db.rpc('shared_list');
    final map = <int, List<String>>{};
    for (final r in rows) {
      (map[r['task_id'] as int] ??= [])
          .add('${r['name']} (${r['can_edit'] ? 'Editor' : 'Viewer'})');
    }
    return map.map((k, v) => MapEntry(k, v.join(', ')));
  }

  static Future<void> share(int id, String email, String access) =>
      db.rpc('share_task', params: {'task': id, 'email': email, 'access': access});
  static Future<List<dynamic>> history(int id) async =>
      await db.rpc('history_of', params: {'task': id});

  // Comments
  static Future<List<dynamic>> comments(int id) => db
      .from('task_comments')
      .select()
      .eq('task_id', id)
      .order('created_at', ascending: true);
  static Future<void> addComment(int id, String body) =>
      db.from('task_comments').insert({'task_id': id, 'body': body});
  static Future<void> editComment(int id, String body) =>
      db.rpc('edit_comment', params: {'comment': id, 'new_body': body});
  static Future<void> deleteComment(int id) =>
      db.rpc('delete_comment', params: {'comment': id});

  // Users
  static Future<void> removeUser(String id) =>
      db.rpc('remove_user', params: {'target': id});
  static Future<void> createUser(String name, String email, String password) =>
      db.functions.invoke(createUserFunction,
          body: {'name': name, 'email': email, 'password': password});
}
