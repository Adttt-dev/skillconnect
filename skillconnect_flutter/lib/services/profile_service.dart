import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:skillconnect/models/user_model.dart';
import 'package:skillconnect/services/api_service.dart';

class ProfileService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _api.get('/user');
      if (_api.isSuccess(response.statusCode)) {
        final data = _api.parseResponse(response);
        return {'success': true, 'data': UserModel.fromJson(data)};
      }
      return {'success': false, 'message': 'Gagal memuat profil'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> updateProfile(
      String name, String email) async {
    try {
      final response = await _api.post(
        '/update-profile',
        {'name': name, 'email': email},
      );
      final data = _api.parseResponse(response);
      if (_api.isSuccess(response.statusCode)) {
        final user = UserModel.fromJson(data['user'] ?? data);
        return {'success': true, 'data': user};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal memperbarui profil'
      };
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> updateAvatar(File imageFile) async {
    try {
      final multipartFile = await http.MultipartFile.fromPath(
        'avatar',
        imageFile.path,
      );
      final response = await _api.multipartPost(
        '/user/avatar',
        {},
        [multipartFile],
      );
      await response.stream.bytesToString();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true, 'message': 'Avatar berhasil diperbarui'};
      }
      return {'success': false, 'message': 'Gagal memperbarui avatar'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }
}