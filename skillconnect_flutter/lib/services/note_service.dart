import 'package:skillconnect/models/note_model.dart';
import 'package:skillconnect/services/api_service.dart';

class NoteService {
  final ApiService _api = ApiService();

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'] as List;
    }
    return [];
  }

  Future<Map<String, dynamic>> getNotes() async {
    try {
      final response = await _api.get('/notes');
      if (_api.isSuccess(response.statusCode)) {
        final decoded = _api.parseResponse(response);
        final list = _extractList(decoded);
        final notes = list
            .map((e) => NoteModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return {'success': true, 'data': notes};
      }
      return {'success': false, 'message': 'Gagal memuat catatan'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> createNote(String content) async {
    try {
      final response = await _api.post('/notes', {'content': content});
      final data = _api.parseResponseAsMap(response);
      if (_api.isSuccess(response.statusCode)) {
        return {'success': true, 'data': NoteModel.fromJson(data)};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal membuat catatan'
      };
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> updateNote(int id, String content) async {
    try {
      final response = await _api.put('/notes/$id', {'content': content});
      final data = _api.parseResponseAsMap(response);
      if (_api.isSuccess(response.statusCode)) {
        return {'success': true, 'data': NoteModel.fromJson(data)};
      }
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengubah catatan'
      };
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  Future<Map<String, dynamic>> deleteNote(int id) async {
    try {
      final response = await _api.delete('/notes/$id');
      if (_api.isSuccess(response.statusCode)) {
        return {'success': true};
      }
      final data = _api.parseResponse(response);
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal menghapus catatan'
      };
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }
}