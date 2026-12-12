
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import 'package:project_uas/models/task_model.dart';
import 'package:project_uas/repositories/task_repository.dart';
import 'package:project_uas/viewmodels/task_viewmodel.dart';

class FakeDatabase implements Database {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

class FakeTaskRepository extends TaskRepository {
  List<Task> taskList = [];

  FakeTaskRepository() : super(FakeDatabase());

  @override
  Future<List<Task>> getAllTasks() async {
    return taskList;
  }

  @override
  Future<int> addTask(Task task) async {
    taskList.add(task);
    return 1;
  }

  @override
  Future<int> updateTask(Task task) async {
    int index = taskList.indexWhere(
      (item) => item.id == task.id,
    );

    if (index != -1) {
      taskList[index] = task;
    }

    return 1;
  }

  @override
  Future<int> deleteTask(int id) async {
    taskList.removeWhere(
      (task) => task.id == id,
    );

    return 1;
  }

  @override
  Future<int> updateTaskStatus(int id, String status) async {
    int index = taskList.indexWhere(
      (task) => task.id == id,
    );

    if (index != -1) {
      Task oldTask = taskList[index];

      taskList[index] = Task(
        id: oldTask.id,
        courseId: oldTask.courseId,
        title: oldTask.title,
        description: oldTask.description,
        deadline: oldTask.deadline,
        status: status,
        createdAt: oldTask.createdAt,
      );
    }

    return 1;
  }
}

void main() {
  late FakeTaskRepository repository;
  late TaskViewModel viewModel;

  setUp(() async {
    repository = FakeTaskRepository();

    repository.taskList = [
      Task(
        id: 1,
        courseId: 1,
        title: 'Tugas Flutter',
        deadline: '2026-12-20',
        status: 'Belum Selesai',
      ),
      Task(
        id: 2,
        courseId: 1,
        title: 'Tugas Database',
        deadline: '2026-12-25',
        status: 'Selesai',
      ),
      Task(
        id: 3,
        courseId: 2,
        title: 'Tugas Pemrograman',
        deadline: '2026-12-28',
        status: 'Belum Selesai',
      ),
    ];

    viewModel = TaskViewModel(repository);

    await viewModel.loadTasks();
  });

  test('Menghitung total tugas', () {
    expect(viewModel.totalTasks, 3);
  });

  test('Menghitung tugas selesai', () {
    expect(viewModel.completedTasks, 1);
  });

  test('Menghitung tugas belum selesai', () {
    expect(viewModel.pendingTasks, 2);
  });

  test('Mencari tugas berdasarkan judul', () {
    viewModel.setSearchQuery('Flutter');

    expect(viewModel.filteredTasks.length, 1);
    expect(viewModel.filteredTasks.first.title, 'Tugas Flutter');
  });

  test('Memfilter tugas berdasarkan status', () {
    viewModel.setStatusFilter('Selesai');

    expect(viewModel.filteredTasks.length, 1);
    expect(viewModel.filteredTasks.first.title, 'Tugas Database');
  });

  test('Memfilter tugas berdasarkan mata kuliah', () {
    viewModel.setCourseFilter(2);

    expect(viewModel.filteredTasks.length, 1);
    expect(
      viewModel.filteredTasks.first.title,
      'Tugas Pemrograman',
    );
  });

  test('Menghapus seluruh filter', () {
    viewModel.setSearchQuery('Flutter');
    viewModel.setStatusFilter('Selesai');

    viewModel.resetFilters();

    expect(viewModel.filteredTasks.length, 3);
  });

  test('Memeriksa tugas yang terlambat', () {
    Task overdueTask = Task(
      id: 4,
      courseId: 1,
      title: 'Tugas Terlambat',
      deadline: '2020-01-01',
      status: 'Belum Selesai',
    );

    expect(viewModel.isOverdue(overdueTask), true);
  });
}
