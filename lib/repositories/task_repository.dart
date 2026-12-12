
import 'package:sqflite/sqflite.dart';

import '../models/task_model.dart';

class TaskRepository {
  final Database database;

  TaskRepository(this.database);

  // Mengambil seluruh data tugas
  Future<List<Task>> getAllTasks() async {
    final List<Map<String, dynamic>> result =
        await database.query(
      'tasks',
      orderBy: 'deadline ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  // Mengambil tugas berdasarkan ID
  Future<Task?> getTaskById(int id) async {
    final List<Map<String, dynamic>> result =
        await database.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return Task.fromMap(result.first);
  }

  // Menambahkan tugas
  Future<int> addTask(Task task) async {
    return await database.insert(
      'tasks',
      task.toMap(),
    );
  }

  // Mengubah data tugas
  Future<int> updateTask(Task task) async {
    return await database.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // Menghapus tugas
  Future<int> deleteTask(int id) async {
    return await database.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mengambil tugas berdasarkan mata kuliah
  Future<List<Task>> getTasksByCourse(int courseId) async {
    final List<Map<String, dynamic>> result =
        await database.query(
      'tasks',
      where: 'course_id = ?',
      whereArgs: [courseId],
      orderBy: 'deadline ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  // Mengambil tugas berdasarkan status
  Future<List<Task>> getTasksByStatus(String status) async {
    final List<Map<String, dynamic>> result =
        await database.query(
      'tasks',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'deadline ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  // Memperbarui status tugas
  Future<int> updateTaskStatus(int id, String status) async {
    return await database.update(
      'tasks',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
