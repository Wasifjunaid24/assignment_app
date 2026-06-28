import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/course_model.dart';

/// Pure HTTP layer — no state, no storage, no UI.
class CourseRemoteDataSource {
  static const String _base = 'https://jsonplaceholder.typicode.com';
  static const String _ep = '/posts';

  Future<List<CourseModel>> fetchCourses() async {
    final res = await http
        .get(Uri.parse('$_base$_ep?_limit=10'))
        .timeout(const Duration(seconds: 15));
    _check(res);
    final list = json.decode(res.body) as List<dynamic>;
    return list.map((e) => CourseModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CourseModel> addCourse({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    final res = await http
        .post(
          Uri.parse('$_base$_ep'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: json.encode({'title': title, 'body': body, 'userId': userId}),
        )
        .timeout(const Duration(seconds: 15));
    _check(res);
    return CourseModel.fromJson(json.decode(res.body) as Map<String, dynamic>);
  }

  Future<CourseModel> updateCourse(CourseModel course) async {
    final res = await http
        .put(
          Uri.parse('$_base$_ep/${course.id}'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: json.encode(course.toJson()),
        )
        .timeout(const Duration(seconds: 15));
    _check(res);
    return CourseModel.fromJson(json.decode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteCourse(int id) async {
    final res = await http
        .delete(Uri.parse('$_base$_ep/$id'))
        .timeout(const Duration(seconds: 15));
    _check(res);
  }

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw HttpException('HTTP ${res.statusCode}: ${res.reasonPhrase}');
    }
  }
}
