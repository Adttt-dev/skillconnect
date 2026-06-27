class PaymentModel {
  final int id;
  final int? userId;
  final int? courseId;
  final String? paymentMethod;
  final double amount;
  final String status;
  final String? proofOfPayment;
  final String? rejectionReason;
  final String? createdAt;
  final CourseInfo? course;

  PaymentModel({
    required this.id,
    this.userId,
    this.courseId,
    this.paymentMethod,
    required this.amount,
    required this.status,
    this.proofOfPayment,
    this.rejectionReason,
    this.createdAt,
    this.course,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: _toInt(json['id']) ?? 0,
      userId: _toInt(json['user_id']),
      courseId: _toInt(json['course_id']),
      paymentMethod: json['payment_method']?.toString(),
      // amount di DB bisa integer atau decimal
      amount: _toDouble(json['amount']) ?? 0,
      status: json['status']?.toString() ?? 'pending',
      proofOfPayment: json['proof_of_payment']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      createdAt: json['created_at']?.toString(),
      course: json['course'] != null ? CourseInfo.fromJson(json['course']) : null,
    );
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'success':
        return 'Berhasil';
      case 'rejected':
        return 'Ditolak';
      default:
        return status;
    }
  }
}

class CourseInfo {
  final int id;
  final String title;
  final String? image;

  CourseInfo({required this.id, required this.title, this.image});

  factory CourseInfo.fromJson(Map<String, dynamic> json) {
    return CourseInfo(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      image: json['image'],
    );
  }
}