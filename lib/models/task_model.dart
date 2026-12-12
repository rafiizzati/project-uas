
class Task {
  int? id;
  int courseId;
  String title;
  String? description;
  String deadline;
  String status;
  String? createdAt;

  Task({
    this.id,
    required this.courseId,
    required this.title,
    this.description,
    required this.deadline,
    this.status = 'Belum Selesai',
    this.createdAt,
  });

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      courseId: map['course_id'],
      title: map['title'],
      description: map['description'],
      deadline: map['deadline'],
      status: map['status'],
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      'course_id': courseId,
      'title': title,
      'description': description,
      'deadline': deadline,
      'status': status,
      'created_at': createdAt,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }
}
