import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/course_model.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _endpoint = '/posts';

  // ── READ ──────────────────────────────────────────────────────────────────
  /// Fetch the first 10 posts and treat them as courses.
  Future<List<CourseModel>> fetchCourses() async {
    final uri = Uri.parse('$_baseUrl$_endpoint?_limit=10');
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      _checkStatus(response);
      final List<dynamic> data = json.decode(response.body) as List<dynamic>;
      return data.map((e) => CourseModel.fromJson(e as Map<String, dynamic>)).toList();
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on HttpException catch (e) {
      throw Exception('Server error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to fetch courses: $e');
    }
  }

  // ── CREATE ────────────────────────────────────────────────────────────────
  /// POST a new course. JSONPlaceholder echoes back the body with id = 101.
  Future<CourseModel> addCourse({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    final uri = Uri.parse('$_baseUrl$_endpoint');
    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: json.encode({'title': title, 'body': body, 'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      _checkStatus(response);
      final data = json.decode(response.body) as Map<String, dynamic>;
      return CourseModel.fromJson(data);
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } catch (e) {
      throw Exception('Failed to add course: $e');
    }
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  /// PUT an updated course. JSONPlaceholder echoes back the updated object.
  Future<CourseModel> updateCourse(CourseModel course) async {
    final uri = Uri.parse('$_baseUrl$_endpoint/${course.id}');
    try {
      final response = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: json.encode(course.toJson()),
          )
          .timeout(const Duration(seconds: 15));
      _checkStatus(response);
      final data = json.decode(response.body) as Map<String, dynamic>;
      return CourseModel.fromJson(data);
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } catch (e) {
      throw Exception('Failed to update course: $e');
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  /// DELETE a course by id. JSONPlaceholder returns 200 with empty body {}.
  Future<void> deleteCourse(int id) async {
    final uri = Uri.parse('$_baseUrl$_endpoint/$id');
    try {
      final response =
          await http.delete(uri).timeout(const Duration(seconds: 15));
      _checkStatus(response);
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } catch (e) {
      throw Exception('Failed to delete course: $e');
    }
  }

  // ── HELPER ────────────────────────────────────────────────────────────────
  void _checkStatus(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
          'Status ${response.statusCode}: ${response.reasonPhrase}');
    }
  }
}
