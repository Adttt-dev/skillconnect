class NoteModel {
  final int id;
  final int? userId;
  final String content;
  final String? createdAt;
  final String? updatedAt;

  NoteModel({
    required this.id,
    this.userId,
    required this.content,
    this.createdAt,
    this.updatedAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] ?? 0,
      userId: json['user_id'],
      content: json['content'] ?? '',
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'content': content,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}