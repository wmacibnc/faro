import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

final checkinServiceProvider = Provider<CheckinService>((ref) {
  final api = ref.watch(apiServiceProvider);
  return CheckinService(api);
});

class CheckinService {
  final ApiService _api;

  CheckinService(this._api);

  Future<Map<String, dynamic>> createCheckin(String status) async {
    final response = await _api.post('/checkin', data: {'status': status});
    return response.data;
  }

  Future<Map<String, dynamic>?> getTodayCheckin() async {
    try {
      final response = await _api.get('/checkin/today');
      return response.data;
    } catch (e) {
      return null;
    }
  }

  Future<List<dynamic>> getHistory() async {
    final response = await _api.get('/checkin/history');
    return response.data;
  }
}
