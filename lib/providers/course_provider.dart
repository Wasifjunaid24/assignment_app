import 'package:flutter/foundation.dart';
import '../models/course_model.dart';
import '../data/repository/course_repository.dart';

enum CourseStatus { idle, loading, success, error, empty }

/// Provider-based state management.
/// Handles: loading, success, error, empty states + optimistic UI.
class CourseProvider extends ChangeNotifier {
  final CourseRepository _repo;

  CourseProvider({CourseRepository? repo})
      : _repo = repo ?? CourseRepository();

  List<CourseModel> _courses = [];
  List<CourseModel> _filtered = [];
  CourseStatus _status = CourseStatus.idle;
  String _errorMessage = '';
  String _searchQuery = '';
  bool _isOffline = false;

  // ── Getters ───────────────────────────────────────────────────────────────
  List<CourseModel> get courses => _filtered;
  CourseStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isLoading => _status == CourseStatus.loading;
  bool get isOffline => _isOffline;
  String get searchQuery => _searchQuery;

  // ── FETCH ──────────────────────────────────────────────────────────────────
  Future<void> fetchCourses({bool forceRefresh = false}) async {
    _setStatus(CourseStatus.loading);
    _isOffline = false;
    try {
      _courses = await _repo.getCourses(forceRefresh: forceRefresh);
      _applySearch();
      _setStatus(_courses.isEmpty ? CourseStatus.empty : CourseStatus.success);
    } catch (e) {
      final msg = _cleanError(e);
      if (msg.toLowerCase().contains('no internet') ||
          msg.toLowerCase().contains('offline')) {
        _isOffline = true;
      }
      _errorMessage = msg;
      _setStatus(CourseStatus.error);
    }
  }

  // ── ADD (optimistic) ───────────────────────────────────────────────────────
  Future<bool> addCourse({required String title, required String body}) async {
    // Optimistic: insert a temporary entry immediately
    final tempId = DateTime.now().millisecondsSinceEpoch * -1;
    final optimistic = CourseModel(
        id: tempId, userId: 1, title: title, body: body);
    _courses.insert(0, optimistic);
    _applySearch();
    notifyListeners();

    try {
      final real = await _repo.addCourse(title: title, body: body);
      // Replace temp with real (keep a unique local id since JSONPlaceholder
      // always returns 101)
      final idx = _courses.indexWhere((c) => c.id == tempId);
      if (idx != -1) {
        _courses[idx] = real.copyWith(id: tempId); // keep stable ui id
      }
      _applySearch();
      _setStatus(CourseStatus.success);
      return true;
    } catch (e) {
      // Rollback
      _courses.removeWhere((c) => c.id == tempId);
      _applySearch();
      _errorMessage = _cleanError(e);
      _setStatus(CourseStatus.error);
      return false;
    }
  }

  // ── UPDATE (optimistic) ────────────────────────────────────────────────────
  Future<bool> updateCourse(CourseModel updated) async {
    final idx = _courses.indexWhere((c) => c.id == updated.id);
    final backup = idx != -1 ? _courses[idx] : null;

    // Optimistic: swap immediately
    if (idx != -1) {
      _courses[idx] = updated;
      _applySearch();
      notifyListeners();
    }

    try {
      final fromApi = await _repo.updateCourse(updated);
      if (idx != -1) _courses[idx] = fromApi;
      _applySearch();
      _setStatus(CourseStatus.success);
      return true;
    } catch (e) {
      // Rollback
      if (idx != -1 && backup != null) _courses[idx] = backup;
      _applySearch();
      _errorMessage = _cleanError(e);
      _setStatus(CourseStatus.error);
      return false;
    }
  }

  // ── DELETE (optimistic) ────────────────────────────────────────────────────
  Future<bool> deleteCourse(int id) async {
    final idx = _courses.indexWhere((c) => c.id == id);
    final backup = idx != -1 ? _courses[idx] : null;

    // Optimistic: remove immediately
    if (idx != -1) {
      _courses.removeAt(idx);
      _applySearch();
      notifyListeners();
    }

    try {
      await _repo.deleteCourse(id);
      _setStatus(CourseStatus.success);
      return true;
    } catch (e) {
      // Rollback: re-insert at original position
      if (idx != -1 && backup != null) _courses.insert(idx, backup);
      _applySearch();
      _errorMessage = _cleanError(e);
      _setStatus(CourseStatus.error);
      return false;
    }
  }

  // ── SEARCH / FILTER ────────────────────────────────────────────────────────
  void search(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applySearch();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filtered = List.from(_courses);
    } else {
      _filtered = _courses
          .where((c) =>
              c.title.toLowerCase().contains(_searchQuery) ||
              c.body.toLowerCase().contains(_searchQuery))
          .toList();
    }
  }

  // ── PRIVATE ────────────────────────────────────────────────────────────────
  void _setStatus(CourseStatus s) {
    _status = s;
    notifyListeners();
  }

  String _cleanError(Object e) =>
      e.toString().replaceFirst('Exception: ', '').replaceFirst('SocketException: ', '');
}
