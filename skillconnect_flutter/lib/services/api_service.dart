import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillconnect/config/app_config.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 30);

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.tokenKey);
  }

  Future<Map<String, String>> getHeaders({bool withAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
    if (withAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<http.Response> get(String endpoint, {bool withAuth = true}) async {
    final headers = await getHeaders(withAuth: withAuth);
    final uri = Uri.parse('${AppConfig.apiUrl}$endpoint');
    return http.get(uri, headers: headers).timeout(_timeout);
  }

  Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    final headers = await getHeaders(withAuth: withAuth);
    final uri = Uri.parse('${AppConfig.apiUrl}$endpoint');
    return http
        .post(uri, headers: headers, body: jsonEncode(body))
        .timeout(_timeout);
  }

  Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    final headers = await getHeaders(withAuth: withAuth);
    final uri = Uri.parse('${AppConfig.apiUrl}$endpoint');
    return http
        .put(uri, headers: headers, body: jsonEncode(body))
        .timeout(_timeout);
  }

  Future<http.Response> delete(String endpoint, {bool withAuth = true}) async {
    final headers = await getHeaders(withAuth: withAuth);
    final uri = Uri.parse('${AppConfig.apiUrl}$endpoint');
    return http.delete(uri, headers: headers).timeout(_timeout);
  }

  Future<http.StreamedResponse> multipartPost(
    String endpoint,
    Map<String, String> fields,
    List<http.MultipartFile> files, {
    bool withAuth = true,
  }) async {
    final token = await getToken();
    final uri = Uri.parse('${AppConfig.apiUrl}$endpoint');
    final request = http.MultipartRequest('POST', uri);
    request.headers['Accept'] = 'application/json';
    request.headers['ngrok-skip-browser-warning'] = 'true';
    if (withAuth && token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.fields.addAll(fields);
    request.files.addAll(files);
    return request.send();
  }

  dynamic parseResponse(http.Response response) {
    debugPrint('[parseResponse] status=${response.statusCode}');
    debugPrint('[parseResponse] body=${response.body}');
    try {
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint('[parseResponse] jsonDecode error: $e');
      return {'message': 'Respons server tidak valid'};
    }
  }

  Map<String, dynamic> parseResponseAsMap(http.Response response) {
    final decoded = parseResponse(response);
    if (decoded is Map<String, dynamic>) return decoded;
    return {'message': 'Respons server tidak valid'};
  }

  bool isSuccess(int statusCode) => statusCode >= 200 && statusCode < 300;

  String getImageUrl(String? imagePath) => ApiService.imageUrl(imagePath);

  static String imageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '${AppConfig.baseUrl}/storage/placeholder.png';
    }
    if (imagePath.startsWith('http')) {
      final uri = Uri.tryParse(imagePath);
      if (uri != null &&
          (uri.host == 'localhost' ||
              uri.host == '127.0.0.1' ||
              uri.host == '10.0.2.2' ||
              RegExp(r'^192\.168\.\d+\.\d+$').hasMatch(uri.host))) {
        final originalBase = '${uri.scheme}://${uri.authority}';
        return imagePath.replaceFirst(originalBase, AppConfig.baseUrl);
      }
      return imagePath;
    }
    return '${AppConfig.storageUrl}/$imagePath';
  }

  /// Cek koneksi ke server sebelum request
  static Future<bool> checkConnectivity() async {
    try {
      final uri = Uri.parse(AppConfig.baseUrl);
      final response = await http
          .get(uri, headers: {'ngrok-skip-browser-warning': 'true'})
          .timeout(const Duration(seconds: 8));
      return response.statusCode < 500;
    } catch (_) {
      return false;
    }
  }

  /// Terjemahkan exception ke pesan yang informatif
  static String handleException(dynamic e) {
    if (kDebugMode) debugPrint('[API Error] $e');
    if (e is TimeoutException) return 'Koneksi timeout, coba lagi';
    if (e is SocketException) {
      if (kDebugMode) debugPrint('[SocketError] ${e.osError?.message}');
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda';
    }
    if (e is HandshakeException) return 'Gagal membuat koneksi aman. Coba gunakan jaringan lain';
    if (e is HttpException) return 'Terjadi kesalahan koneksi';
    if (e is FormatException) return 'Format data tidak valid';
    if (e is TypeError) return 'Error parsing data: ${e.toString().split('\n').first}';
    return 'Tidak dapat terhubung ke server';
  }
}
