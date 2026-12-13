
import '../data/database_helper.dart';
import '../models/task_model.dart';

class TaskRepository {
  final DatabaseHelper helper;

  TaskRepository(this.helper);

  Future<List<Task>> getAllTasks() async {
    final db = await helper.database;

    final result = await db.query(
      'tasks',
      orderBy: 'due_date ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<Task?> getTaskById(int id) async {
    final db = await helper.database;

    final result = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Task.fromMap(result.first);
  }

  Future<int> addTask(Task task) async {
    final db = await helper.database;
    return db.insert('tasks', task.toMap());
  }

  Future<int> updateTask(Task task) async {
    final db = await helper.database;

    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await helper.database;

    return db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Task>> getTasksByCourse(int courseId) async {
    final db = await helper.database;

    final result = await db.query(
      'tasks',
      where: 'course_id = ?',
      whereArgs: [courseId],
      orderBy: 'due_date ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<List<Task>> getTasksByStatus(String status) async {
    final db = await helper.database;
    final storedStatus = status == 'Selesai' ? 'done' : 'todo';

    final result = await db.query(
      'tasks',
      where: 'status = ?',
      whereArgs: [storedStatus],
      orderBy: 'due_date ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<int> updateTaskStatus(int id, String status) async {
    final db = await helper.database;

    return db.update(
      'tasks',
      {
        'status': status == 'Selesai' ? 'done' : 'todo',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
