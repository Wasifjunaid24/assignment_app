import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../models/course_model.dart';
import '../local/course_local_datasource.dart';
import '../remote/course_remote_datasource.dart';

/// The single source of truth.
/// Decides whether to use API or local cache based on connectivity.
/// UI and Provider never talk directly to API or Hive.
class CourseRepository {
  final CourseRemoteDataSource _remote;
  final CourseLocalDataSource _local;

  CourseRepository({
    CourseRemoteDataSource? remote,
    CourseLocalDataSource? local,
  })  : _remote = remote ?? CourseRemoteDataSource(),
        _local = local ?? CourseLocalDataSource();

  // ── READ ──────────────────────────────────────────────────────────────────
  /// Returns cached data immediately if available, then tries to sync from API.
  /// If offline, returns cached data. If no cache + offline, throws.
  Future<List<CourseModel>> getCourses({bool forceRefresh = false}) async {
    final isOnline = await _isConnected();

    if (isOnline) {
      try {
        final courses = await _remote.fetchCourses();
        await _local.saveCourses(courses); // update cache
        return courses;
      } catch (_) {
        // API failed – fall back to cache
        if (await _local.hasData()) return _local.getCourses();
        rethrow;
      }
    } else {
      if (await _local.hasData()) return _local.getCourses();
      throw const SocketException('No internet and no cached data available.');
    }
  }

  // ── CREATE ────────────────────────────────────────────────────────────────
  Future<CourseModel> addCourse({
    required String title,
    required String body,
  }) async {
    _requireConnection();
    final created = await _remote.addCourse(title: title, body: body);
    await _local.saveCourse(created);
    return created;
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  Future<CourseModel> updateCourse(CourseModel course) async {
    _requireConnection();
    final updated = await _remote.updateCourse(course);
    // JSONPlaceholder echoes back the same id; keep original id in cache
    final toSave = updated.copyWith(id: course.id);
    await _local.saveCourse(toSave);
    return toSave;
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    _requireConnection();
    await _remote.deleteCourse(id);
    await _local.deleteCourse(id);
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────
  Future<bool> _isConnected() async {
    final result = await Connectivity().checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  Future<void> _requireConnection() async {
    if (!await _isConnected()) {
      throw const SocketException(
          'This action requires an internet connection.');
    }
  }
}
