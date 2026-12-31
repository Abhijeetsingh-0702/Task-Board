const statuses = {
  1: 'To do',
  2: 'In progress',
  3: 'Development completed',
  4: 'In testing',
  5: 'Done',
};

String day(DateTime d) => d.toIso8601String().substring(0, 10);

class Task {
  Task.fromMap(Map<String, dynamic> m)
      : id = m['id'],
        title = m['title'],
        description = m['description'],
        status = m['status'],
        assignedTo = m['assigned_to'],
        owner = m['profiles']?['name'] ?? '',
        date = m['task_date'],
        due = m['due_date'],
        completed = m['completed_at'] == null
            ? null
            : day(DateTime.parse(m['completed_at']).toLocal()),
        active = m['is_active'];

  final int id, active, status;
  final String title, description, assignedTo, owner, date;
  final String? completed, due;

  bool get overdue => due != null && status != 5 && due!.compareTo(day(DateTime.now())) < 0;
}
