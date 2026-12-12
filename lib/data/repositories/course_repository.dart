import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/course.dart';

/// Dilempar saat mata kuliah masih punya tugas (integritas relasi).
class CourseInUseException implements Exception {
  final int taskCount;
  const CourseInUseException(this.taskCount);

  @override
  String toString() =>
      'Mata kuliah masih memiliki $taskCount tugas. Hapus tugasnya dulu.';
}

class CourseRepository {
  CourseRepository(this._helper);
  final DatabaseHelper _helper;

  Future<List<Course>> getCourses() async {
    final db = await _helper.database;
    final rows = await db.query('courses', orderBy: 'name COLLATE NOCASE');
    return rows.map(Course.fromMap).toList();
  }

  Future<int> addCourse(Course c) async {
    final db = await _helper.database;
    return db.insert('courses', c.toMap());
  }

  Future<void> updateCourse(Course c) async {
    final db = await _helper.database;
    await db.update('courses', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  /// Diblokir jika masih ada tugas (strategi: RESTRICT).
  Future<void> deleteCourse(int id) async {
    final db = await _helper.database;
    final count = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(*) FROM tasks WHERE course_id = ?', [id])) ??
        0;
    if (count > 0) throw CourseInUseException(count);
    await db.delete('courses', where: 'id = ?', whereArgs: [id]);
  }
}