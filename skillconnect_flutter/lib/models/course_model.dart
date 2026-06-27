class CourseModel {
  final int id;
  final String title;
  final String? category;
  final double price;
  final String? duration;
  final String? description;
  final String? image;
  final double? rating;
  final int? studentsCount;
  final String? difficultyLevel;
  final int? progress;
  final String? status;
  final double? userMatchScore;

  CourseModel({
    required this.id,
    required this.title,
    this.category,
    required this.price,
    this.duration,
    this.description,
    this.image,
    this.rating,
    this.studentsCount,
    this.difficultyLevel,
    this.progress,
    this.status,
    this.userMatchScore,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: _toInt(json['id']) ?? 0,
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString(),
      price: _toDouble(json['price']) ?? 0,
      duration: json['duration']?.toString(),
      description: json['description']?.toString(),
      image: json['image']?.toString(),
      rating: _toDouble(json['rating']),
      studentsCount: _toInt(json['students_count']),
      difficultyLevel: json['difficulty_level']?.toString(),
      progress: _toInt(json['progress']),
      status: json['status']?.toString(),
      userMatchScore: _toDouble(json['user_match_score']),
    );
  }

  // Helper: konversi dynamic → int aman (handle int, double, String)
  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  // Helper: konversi dynamic → double aman (handle int, double, String)
  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'price': price,
      'duration': duration,
      'description': description,
      'image': image,
      'rating': rating,
      'students_count': studentsCount,
      'difficulty_level': difficultyLevel,
      'progress': progress,
      'status': status,
    };
  }
}
