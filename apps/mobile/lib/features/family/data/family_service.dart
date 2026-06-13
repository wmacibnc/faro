import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

final familyServiceProvider = Provider<FamilyService>((ref) {
  final api = ref.watch(apiServiceProvider);
  return FamilyService(api);
});

class FamilyService {
  final ApiService _api;

  FamilyService(this._api);

  Future<List<dynamic>> getFamilies() async {
    final response = await _api.get('/families');
    return response.data;
  }

  Future<Map<String, dynamic>> createFamily(String name) async {
    final response = await _api.post('/families', data: {'name': name});
    return response.data;
  }

  Future<void> updateFamily(String familyId, String name) async {
    await _api.put('/families/$familyId', data: {'name': name});
  }

  Future<Map<String, dynamic>> generateInviteCode(String familyId) async {
    final response = await _api.post('/families/$familyId/invite');
    return response.data;
  }

  Future<Map<String, dynamic>> joinFamily(String code) async {
    final response = await _api.post('/families/join', data: {'code': code});
    return response.data;
  }

  Future<void> removeMember(String familyId, String memberId) async {
    await _api.delete('/families/$familyId/members/$memberId');
  }
}
