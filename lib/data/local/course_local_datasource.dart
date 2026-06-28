import 'package:hive_flutter/hive_flutter.dart';
import '../../models/course_model.dart';

/// Handles all Hive read/write operations.
/// No HTTP, no business logic – pure local storage.
class CourseLocalDataSource {
  static const String _boxName = 'courses';

  Future<Box<CourseModel>> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) return Hive.box<CourseModel>(_boxName);
    return Hive.openBox<CourseModel>(_boxName);
  }

  Future<List<CourseModel>> getCourses() async {
    final box = await _openBox();
    return box.values.toList();
  }

  Future<void> saveCourses(List<CourseModel> courses) async {
    final box = await _openBox();
    await box.clear();
    final map = {for (final c in courses) c.id.toString(): c};
    await box.putAll(map);
  }

  Future<void> saveCourse(CourseModel course) async {
    final box = await _openBox();
    await box.put(course.id.toString(), course);
  }

  Future<void> deleteCourse(int id) async {
    final box = await _openBox();
    await box.delete(id.toString());
  }

  Future<bool> hasData() async {
    final box = await _openBox();
    return box.isNotEmpty;
  }

  Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}
