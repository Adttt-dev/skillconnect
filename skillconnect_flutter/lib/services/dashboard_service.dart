import 'package:skillconnect/models/dashboard_model.dart';
import 'package:skillconnect/services/api_service.dart';

class DashboardService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await _api.get('/dashboard-stats');
      if (_api.isSuccess(response.statusCode)) {
        final data = _api.parseResponseAsMap(response);
        return {'success': true, 'data': DashboardData.fromJson(data)};
      }
      return {'success': false, 'message': 'Gagal memuat statistik'};
    } catch (e) {
      return {'success': false, 'message': ApiService.handleException(e)};
    }
  }
}
