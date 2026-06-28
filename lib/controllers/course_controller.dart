import 'package:flutter/foundation.dart';
import '../models/course_model.dart';
import '../services/course_service.dart';

enum CourseState { idle, loading, success, error }

class CourseController extends ChangeNotifier {
  final CourseService _service = CourseService();

  List<CourseModel> _courses = [];
  CourseState _state = CourseState.idle;
  String _errorMessage = '';

  List<CourseModel> get courses => List.unmodifiable(_courses);
  CourseState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == CourseState.loading;

  // ── FETCH ──────────────────────────────────────────────────────────────────
  Future<void> fetchCourses() async {
    _setState(CourseState.loading);
    try {
      _courses = await _service.fetchCourses();
      _setState(CourseState.success);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setState(CourseState.error);
    }
  }

  // ── ADD ────────────────────────────────────────────────────────────────────
  Future<bool> addCourse({required String title, required String body}) async {
    _setState(CourseState.loading);
    try {
      final newCourse = await _service.addCourse(title: title, body: body);
      // JSONPlaceholder always returns id=101; give it a unique local id.
      final localId = (_courses.isEmpty ? 0 : _courses.first.id) - 1;
      _courses.insert(0, newCourse.copyWith(id: localId < 0 ? localId : -_courses.length));
      _setState(CourseState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setState(CourseState.error);
      return false;
    }
  }

  // ── UPDATE ─────────────────────────────────────────────────────────────────
  Future<bool> updateCourse(CourseModel course) async {
    _setState(CourseState.loading);
    try {
      final updated = await _service.updateCourse(course);
      final index = _courses.indexWhere((c) => c.id == course.id);
      if (index != -1) {
        _courses[index] = updated.copyWith(id: course.id);
      }
      _setState(CourseState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setState(CourseState.error);
      return false;
    }
  }

  // ── DELETE ─────────────────────────────────────────────────────────────────
  Future<bool> deleteCourse(int id) async {
    _setState(CourseState.loading);
    try {
      await _service.deleteCourse(id);
      _courses.removeWhere((c) => c.id == id);
      _setState(CourseState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setState(CourseState.error);
      return false;
    }
  }

  // ── PRIVATE ────────────────────────────────────────────────────────────────
  void _setState(CourseState s) {
    _state = s;
    notifyListeners();
  }
}
