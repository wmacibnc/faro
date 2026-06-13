import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';

final petServiceProvider = Provider<PetService>((ref) {
  final api = ref.watch(apiServiceProvider);
  return PetService(api);
});

class PetService {
  final ApiService _api;

  PetService(this._api);

  Future<List<dynamic>> getPets() async {
    final response = await _api.get('/pets');
    return response.data;
  }

  Future<Map<String, dynamic>> createPet({
    required String name,
    String? breed,
    String? color,
    String? notes,
  }) async {
    final response = await _api.post('/pets', data: {
      'name': name,
      'breed': breed,
      'color': color,
      'notes': notes,
    });
    return response.data;
  }

  Future<void> updatePet(String petId, {
    String? name, String? breed, String? color, String? notes,
  }) async {
    await _api.put('/pets/$petId', data: {
      if (name != null) 'name': name,
      if (breed != null) 'breed': breed,
      if (color != null) 'color': color,
      if (notes != null) 'notes': notes,
    });
  }

  Future<void> deletePet(String petId) async {
    await _api.delete('/pets/$petId');
  }

  Future<Map<String, dynamic>> createAlert({
    required String petId,
    required double latitude,
    required double longitude,
    String? message,
  }) async {
    final response = await _api.post('/pets/alert', data: {
      'petId': petId,
      'latitude': latitude,
      'longitude': longitude,
      'message': message,
    });
    return response.data;
  }

  Future<List<dynamic>> getAlerts() async {
    final response = await _api.get('/pets/alerts');
    return response.data;
  }

  Future<void> cancelAlert(String alertId) async {
    await _api.put('/pets/alert/$alertId/cancel');
  }
}
