import 'package:flutter/foundation.dart';

import '../data/models/course.dart';
import '../data/repositories/course_repository.dart';
import 'view_state.dart';

class CourseViewModel extends ChangeNotifier {
  CourseViewModel(this._repo, {this.onChanged});

  final CourseRepository _repo;

  /// Dipanggil setelah data mata kuliah berubah (agar daftar tugas ikut segar).
  final Future<void> Function()? onChanged;

  ViewState _state = ViewState.loading;
  List<Course> _courses = [];
  String? _errorMessage;
  String? _lastError;

  ViewState get state => _state;
  List<Course> get courses => List.unmodifiable(_courses);
  String? get errorMessage => _errorMessage;
  String? get lastError => _lastError;

  Future<void> load() async {
    try {
      _courses = await _repo.getCourses();
      _state = _courses.isEmpty ? ViewState.empty : ViewState.success;
      _errorMessage = null;
      _lastError = null;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = 'Gagal memuat mata kuliah: $e';
    }
    notifyListeners();
  }

  Future<void> retry() async {
    _state = ViewState.loading;
    notifyListeners();
    await load();
  }

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      _lastError = null;
      await load();
      await onChanged?.call();
      return true;
    } on CourseInUseException catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    } catch (e) {
      _lastError = 'Gagal menyimpan: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> saveCourse(Course c) =>
      _run(() => c.id == null ? _repo.addCourse(c) : _repo.updateCourse(c));

  Future<bool> deleteCourse(int id) => _run(() => _repo.deleteCourse(id));
}