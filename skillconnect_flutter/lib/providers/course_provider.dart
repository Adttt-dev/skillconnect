import 'package:flutter/material.dart';
import 'package:skillconnect/models/course_model.dart';
import 'package:skillconnect/models/lesson_model.dart';
import 'package:skillconnect/services/course_service.dart';

class CourseProvider extends ChangeNotifier {
  final CourseService _courseService = CourseService();

  List<CourseModel> _courses = [];
  List<CourseModel> _myCourses = [];
  List<CourseModel> _certificates = [];
  List<LessonModel> _lessons = [];
  List<CourseModel> _recommendations = [];
  List<String> _categories = [];
  CourseModel? _selectedCourse;
  CourseModel? _bestMatch;

  bool _isLoadingCourses = false;
  bool _isLoadingMyCourses = false;
  bool _isLoadingLessons = false;
  bool _isLoadingDetail = false;
  bool _isUpdatingProgress = false;
  bool _isLoadingRecommendations = false;
  String? _errorMessage;

  List<CourseModel> get courses => _courses;
  List<CourseModel> get myCourses => _myCourses;
  List<CourseModel> get certificates => _certificates;
  List<LessonModel> get lessons => _lessons;
  List<CourseModel> get recommendations => _recommendations;
  List<String> get categories => _categories;
  CourseModel? get selectedCourse => _selectedCourse;
  CourseModel? get bestMatch => _bestMatch;
  bool get isLoadingCourses => _isLoadingCourses;
  bool get isLoadingMyCourses => _isLoadingMyCourses;
  bool get isLoadingLessons => _isLoadingLessons;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isUpdatingProgress => _isUpdatingProgress;
  bool get isLoadingRecommendations => _isLoadingRecommendations;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCourses() async {
    _isLoadingCourses = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _courseService.getCourses();
    if (result['success']) {
      _courses = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoadingCourses = false;
    notifyListeners();
  }

  Future<void> fetchCourseDetail(int id) async {
    _isLoadingDetail = true;
    _selectedCourse = null;
    notifyListeners();

    final result = await _courseService.getCourseDetail(id);
    if (result['success']) {
      _selectedCourse = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoadingDetail = false;
    notifyListeners();
  }

  Future<void> fetchLessons(int courseId) async {
    _isLoadingLessons = true;
    _lessons = [];
    _errorMessage = null;
    notifyListeners();

    final result = await _courseService.getLessons(courseId);
    if (result['success']) {
      _lessons = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoadingLessons = false;
    notifyListeners();
  }

  Future<void> fetchMyCourses() async {
    _isLoadingMyCourses = true;
    notifyListeners();

    final result = await _courseService.getMyCourses();
    if (result['success']) {
      _myCourses = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoadingMyCourses = false;
    notifyListeners();
  }

  Future<void> fetchCertificates() async {
    _isLoadingMyCourses = true;
    notifyListeners();

    final result = await _courseService.getMyCertificates();
    if (result['success']) {
      _certificates = result['data'];
    } else {
      _errorMessage = result['message'];
    }
    _isLoadingMyCourses = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> updateProgress(int courseId) async {
    _isUpdatingProgress = true;
    notifyListeners();
    final result = await _courseService.updateProgress(courseId);
    _isUpdatingProgress = false;
    notifyListeners();
    return result;
  }

  Future<Map<String, dynamic>> completeLesson(int lessonId) async {
    _isUpdatingProgress = true;
    notifyListeners();
    final result = await _courseService.completeLesson(lessonId);
    _isUpdatingProgress = false;
    notifyListeners();
    return result;
  }

  Future<void> fetchRecommendations({
    String? category,
    int prefPrice = 1,
    int prefRating = 1,
  }) async {
    _isLoadingRecommendations = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _courseService.getRecommendations(
      category: category,
      prefPrice: prefPrice,
      prefRating: prefRating,
    );

    if (result['success']) {
      _recommendations = result['data'];
      _bestMatch = result['best_match'];
      if ((result['categories'] as List).isNotEmpty) {
        _categories = List<String>.from(result['categories']);
      }
    } else {
      _errorMessage = result['message'];
    }
    _isLoadingRecommendations = false;
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    if (_categories.isNotEmpty) return;
    final result = await _courseService.getRecommendations();
    if (result['success']) {
      _categories = List<String>.from(result['categories']);
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}