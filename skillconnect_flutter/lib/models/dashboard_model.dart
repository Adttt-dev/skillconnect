import 'package:skillconnect/models/course_model.dart';

class DashboardStats {
  final int activeCourses;
  final int finishedCourses;
  final double totalInvestment;

  DashboardStats({
    required this.activeCourses,
    required this.finishedCourses,
    required this.totalInvestment,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      activeCourses: _toInt(json['active_courses']),
      finishedCourses: _toInt(json['finished_courses']),
      totalInvestment: _toDouble(json['total_investment']),
    );
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}

class DashboardData {
  final DashboardStats stats;
  final CourseModel? lastCourse;
  final List<RecentCourse> recentCourses;

  DashboardData({
    required this.stats,
    this.lastCourse,
    required this.recentCourses,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      stats: DashboardStats.fromJson(json['stats'] ?? {}),
      lastCourse: json['last_course'] != null
          ? CourseModel.fromJson(json['last_course'])
          : null,
      recentCourses: (json['recent_courses'] as List<dynamic>? ?? [])
          .map((e) => RecentCourse.fromJson(e))
          .toList(),
    );
  }
}

class RecentCourse {
  final int id;
  final String title;
  final int progress;
  final String? thumbnail;
  final String? category;
  final String? imageUrl;

  RecentCourse({
    required this.id,
    required this.title,
    required this.progress,
    this.thumbnail,
    this.category,
    this.imageUrl,
  });

  factory RecentCourse.fromJson(Map<String, dynamic> json) {
    return RecentCourse(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      progress: (json['progress'] ?? 0).toInt(),
      thumbnail: json['thumbnail'],
      category: json['category'],
      imageUrl: json['image_url'],
    );
  }
}