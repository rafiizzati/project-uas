
import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository repository;

  TaskViewModel(this.repository);

  // Menyimpan seluruh data tugas
  List<Task> tasks = [];

  // Mengatur loading
  bool isLoading = false;

  // Menyimpan pesan error
  String? errorMessage;

  // Menyimpan kata pencarian
  String searchQuery = '';

  // Filter mata kuliah
  int? selectedCourseId;

  // Filter status tugas
  String selectedStatus = 'Semua';

  // Mengambil seluruh data tugas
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

  // Menambahkan tugas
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

  // Mengubah tugas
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

  // Menghapus tugas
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

  // Mengubah status tugas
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

  // Mengatur pencarian tugas
  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  // Mengatur filter mata kuliah
  void setCourseFilter(int? courseId) {
    selectedCourseId = courseId;
    notifyListeners();
  }

  // Mengatur filter status
  void setStatusFilter(String status) {
    selectedStatus = status;
    notifyListeners();
  }

  // Menghapus seluruh filter
  void resetFilters() {
    searchQuery = '';
    selectedCourseId = null;
    selectedStatus = 'Semua';
    notifyListeners();
  }

  // Mengambil tugas yang sudah difilter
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

  // Menghitung seluruh tugas
  int get totalTasks {
    return tasks.length;
  }

  // Menghitung tugas selesai
  int get completedTasks {
    return tasks.where((task) {
      return task.status == 'Selesai';
    }).length;
  }

  // Menghitung tugas belum selesai
  int get pendingTasks {
    return tasks.where((task) {
      return task.status == 'Belum Selesai';
    }).length;
  }

  // Memeriksa apakah tugas terlambat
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

  // Mengambil daftar tugas terlambat
  List<Task> get overdueTasks {
    return tasks.where((task) {
      return isOverdue(task);
    }).toList();
  }

  // Menghitung jumlah tugas terlambat
  int get overdueCount {
    return overdueTasks.length;
  }

  // Menghapus pesan error
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
}
