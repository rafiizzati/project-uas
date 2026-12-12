class Course {
  final int? id;
  final String name;
  final String lecturer;

  const Course({this.id, required this.name, this.lecturer = ''});

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'lecturer': lecturer,
      };

  factory Course.fromMap(Map<String, Object?> m) => Course(
        id: m['id'] as int,
        name: m['name'] as String,
        lecturer: (m['lecturer'] as String?) ?? '',
      );
}