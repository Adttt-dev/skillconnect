import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillconnect/config/app_config.dart';
import 'package:skillconnect/models/user_model.dart';
import 'package:skillconnect/services/api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _api.post(
        '/login',
        {'email': email, 'password': password},
        withAuth: false,
      );
      final data = _api.parseResponseAsMap(response);
      if (_api.isSuccess(response.statusCode)) {
        await _saveSession(data);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': data['message'] ?? 'Login gagal'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    try {
      final response = await _api.post(
        '/register',
        {'name': name, 'email': email, 'password': password},
        withAuth: false,
      );
      final data = _api.parseResponseAsMap(response);
      if (_api.isSuccess(response.statusCode)) {
        await _saveSession(data);
        return {'success': true, 'data': data};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Registrasi gagal'
      };
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      await _api.post('/logout', {});
    } catch (_) {}
    await _clearSession();
    return {'success': true};
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConfig.tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<UserModel?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(AppConfig.userKey);
    if (userJson != null) return UserModel.fromJsonString(userJson);
    return null;
  }

  Future<void> updateSavedUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.userKey, user.toJsonString());
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    if (data['access_token'] != null) {
      await prefs.setString(AppConfig.tokenKey, data['access_token']);
    }
    if (data['user'] != null) {
      final user = UserModel.fromJson(data['user']);
      await prefs.setString(AppConfig.userKey, user.toJsonString());
    }
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConfig.tokenKey);
    await prefs.remove(AppConfig.userKey);
  }
}
