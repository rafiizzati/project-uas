
import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository repository;

  TaskViewModel(this.repository);

  List<Task> tasks = [];

  bool isLoading = false;

  String? errorMessage;

  String searchQuery = '';

  int? selectedCourseId;

  String selectedStatus = 'Semua';

  Future<void> loadTasks() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      tasks = await repository.getAllTasks();
    } catch (error) {
      errorMessage = 'Gagal mengambil data tugas: $error';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    try {
      errorMessage = null;
      await repository.addTask(task);
      await loadTasks();
    } catch (error) {
      errorMessage = 'Gagal menambahkan tugas: $error';
      notifyListeners();
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      errorMessage = null;
      await repository.updateTask(task);
      await loadTasks();
    } catch (error) {
      errorMessage = 'Gagal mengubah tugas: $error';
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      errorMessage = null;
      await repository.deleteTask(id);
      await loadTasks();
    } catch (error) {
      errorMessage = 'Gagal menghapus tugas: $error';
      notifyListeners();
    }
  }

  Future<void> updateTaskStatus(int id, String status) async {
    try {
      errorMessage = null;
      await repository.updateTaskStatus(id, status);
      await loadTasks();
    } catch (error) {
      errorMessage = 'Gagal mengubah status tugas: $error';
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setCourseFilter(int? courseId) {
    selectedCourseId = courseId;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    selectedStatus = status;
    notifyListeners();
  }

  void resetFilters() {
    searchQuery = '';
    selectedCourseId = null;
    selectedStatus = 'Semua';
    notifyListeners();
  }

  List<Task> get filteredTasks {
    List<Task> result = tasks;

    if (searchQuery.isNotEmpty) {
      result = result.where((task) {
        return task.title.toLowerCase().contains(
              searchQuery.toLowerCase(),
            ) ||
            (task.description ?? '').toLowerCase().contains(
              searchQuery.toLowerCase(),
            );
      }).toList();
    }

    if (selectedCourseId != null) {
      result = result.where((task) {
        return task.courseId == selectedCourseId;
      }).toList();
    }

    if (selectedStatus != 'Semua') {
      result = result.where((task) {
        return task.status == selectedStatus;
      }).toList();
    }

    return result;
  }

  int get totalTasks => tasks.length;

  int get completedTasks {
    return tasks.where((task) {
      return task.status == 'Selesai';
    }).length;
  }

  int get pendingTasks {
    return tasks.where((task) {
      return task.status == 'Belum Selesai';
    }).length;
  }

  bool isOverdue(Task task) {
    DateTime? deadline = DateTime.tryParse(task.deadline);

    if (deadline == null || task.status == 'Selesai') {
      return false;
    }

    DateTime today = DateTime.now();

    DateTime deadlineDate = DateTime(
      deadline.year,
      deadline.month,
      deadline.day,
    );

    DateTime todayDate = DateTime(
      today.year,
      today.month,
      today.day,
    );

    return deadlineDate.isBefore(todayDate);
  }

  List<Task> get overdueTasks {
    return tasks.where((task) {
      return isOverdue(task);
    }).toList();
  }

  int get overdueCount => overdueTasks.length;

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
}
