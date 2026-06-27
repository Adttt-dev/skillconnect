import 'package:skillconnect/models/course_model.dart';
import 'package:skillconnect/models/lesson_model.dart';
import 'package:skillconnect/services/api_service.dart';

class CourseService {
  final ApiService _api = ApiService();

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'] as List;
    }
    return [];
  }

  Future<Map<String, dynamic>> getCourses() async {
    try {
      final response = await _api.get('/courses', withAuth: false);
      if (_api.isSuccess(response.statusCode)) {
        final decoded = _api.parseResponse(response);
        final list = _extractList(decoded);
        final courses = list
            .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return {'success': true, 'data': courses};
      }
      return {'success': false, 'message': 'Gagal memuat kursus'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> getCourseDetail(int id) async {
    try {
      final response = await _api.get('/courses/$id', withAuth: false);
      if (_api.isSuccess(response.statusCode)) {
        final data = _api.parseResponseAsMap(response);
        return {'success': true, 'data': CourseModel.fromJson(data)};
      }
      return {'success': false, 'message': 'Kursus tidak ditemukan'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> getLessons(int courseId) async {
    try {
      final response = await _api.get('/courses/$courseId/lessons');
      if (_api.isSuccess(response.statusCode)) {
        final decoded = _api.parseResponseAsMap(response);
        final list = _extractList(decoded['lessons'] ?? decoded);
        final lessons = list
            .map((e) => LessonModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return {'success': true, 'data': lessons};
      }
      final data = _api.parseResponseAsMap(response);
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal memuat materi'
      };
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> getMyCourses() async {
    try {
      final response = await _api.get('/my-courses');
      if (_api.isSuccess(response.statusCode)) {
        final decoded = _api.parseResponse(response);
        final list = _extractList(decoded);
        final courses = list.map((e) {
          final course = Map<String, dynamic>.from(e as Map);
          // pivot data sudah di-flatten ke root oleh API
          return CourseModel.fromJson(course);
        }).toList();
        return {'success': true, 'data': courses};
      }
      return {'success': false, 'message': 'Gagal memuat kursus saya'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> getMyCertificates() async {
    try {
      final response = await _api.get('/my-certificates');
      if (_api.isSuccess(response.statusCode)) {
        final decoded = _api.parseResponse(response);
        final list = _extractList(decoded);
        final courses = list.map((e) {
          final course = Map<String, dynamic>.from(e as Map);
          return CourseModel.fromJson(course);
        }).toList();
        return {'success': true, 'data': courses};
      }
      return {'success': false, 'message': 'Gagal memuat sertifikat'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> getRecommendations({
    String? category,
    int prefPrice = 1,
    int prefRating = 1,
  }) async {
    try {
      String endpoint =
          '/recommendations?pref_price=$prefPrice&pref_rating=$prefRating';
      if (category != null && category.isNotEmpty) {
        endpoint += '&category=${Uri.encodeComponent(category)}';
      }
      final response = await _api.get(endpoint, withAuth: false);
      if (_api.isSuccess(response.statusCode)) {
        final decoded = _api.parseResponse(response);
        final list = _extractList(decoded);
        final courses = list
            .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
            .toList();
        final bestMatchData = decoded['best_match'];
        final bestMatch = bestMatchData != null
            ? CourseModel.fromJson(bestMatchData as Map<String, dynamic>)
            : null;
        final categories = (decoded['categories'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList();
        return {
          'success': true,
          'data': courses,
          'best_match': bestMatch,
          'categories': categories,
        };
      }
      return {'success': false, 'message': 'Gagal memuat rekomendasi'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> updateProgress(int courseId) async {
    try {
      final response = await _api.post('/courses/$courseId/progress', {});
      if (_api.isSuccess(response.statusCode)) {
        final data = _api.parseResponseAsMap(response);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': 'Gagal update progress'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> completeLesson(int courseId) async {
    try {
      final response = await _api.post('/courses/$courseId/progress', {});
      if (_api.isSuccess(response.statusCode)) {
        final data = _api.parseResponseAsMap(response);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': 'Gagal menyelesaikan materi'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }
}
