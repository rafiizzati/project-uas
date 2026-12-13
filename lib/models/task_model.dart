
class Task {
  int? id;
  int courseId;
  String title;
  String? description;
  String deadline;
  String status;

  Task({
    this.id,
    required this.courseId,
    required this.title,
    this.description,
    required this.deadline,
    this.status = 'Belum Selesai',
  });

  factory Task.fromMap(Map<String, dynamic> map) {
    final storedStatus = map['status'] as String? ?? 'todo';

    return Task(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      title: map['title'] as String,
      description: map['description'] as String?,
      deadline: map['due_date'] as String,
      status: storedStatus == 'done' || storedStatus == 'Selesai'
          ? 'Selesai'
          : 'Belum Selesai',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'course_id': courseId,
      'title': title.trim(),
      'description': description?.trim() ?? '',
      'due_date': deadline,
      'status': status == 'Selesai' ? 'done' : 'todo',
    };
  }
}
