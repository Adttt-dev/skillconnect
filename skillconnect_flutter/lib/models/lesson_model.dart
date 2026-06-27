class LessonModel {
  final int id;
  final int courseId;
  final String title;
  final String? description;
  final String? videoUrl;
  final String? content;
  final int order;

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    this.videoUrl,
    this.content,
    required this.order,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    return LessonModel(
      id: json['id'] ?? 0,
      courseId: json['course_id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      videoUrl: json['video_url'],
      content: json['content'],
      order: json['order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'description': description,
      'video_url': videoUrl,
      'content': content,
      'order': order,
    };
  }
}