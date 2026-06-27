import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:skillconnect/models/payment_model.dart';
import 'package:skillconnect/services/api_service.dart';

class PaymentService {
  final ApiService _api = ApiService();

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'] as List;
    }
    return [];
  }

  Future<Map<String, dynamic>> checkout(
      int courseId, String paymentMethod) async {
    try {
      final response = await _api.post(
        '/checkout/$courseId',
        {'payment_method': paymentMethod},
      );
      final data = _api.parseResponseAsMap(response);
      if (_api.isSuccess(response.statusCode)) {
        return {'success': true, 'data': data};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Checkout gagal'
      };
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> uploadProof(
      int paymentId, File imageFile) async {
    try {
      final multipartFile = await http.MultipartFile.fromPath(
        'proof',
        imageFile.path,
      );
      final response = await _api.multipartPost(
        '/payment/upload/$paymentId',
        {},
        [multipartFile],
      );
      await response.stream.bytesToString();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'message': 'Bukti berhasil diunggah'};
      }
      return {'success': false, 'message': 'Gagal mengunggah bukti'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> getPaymentHistory() async {
    try {
      final response = await _api.get('/payment-history');
      if (_api.isSuccess(response.statusCode)) {
        final decoded = _api.parseResponse(response);
        // Laravel paginate() mengembalikan {current_page, data:[...], ...}
        // _extractList sudah handle format ini
        final list = _extractList(decoded);
        final payments = list
            .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return {'success': true, 'data': payments};
      }
      return {
        'success': false,
        'message': 'Gagal memuat riwayat pembayaran'
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal memuat riwayat: ${e.runtimeType}'
      };
    }
  }
}