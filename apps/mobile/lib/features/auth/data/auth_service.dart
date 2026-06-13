import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final api = ref.watch(apiServiceProvider);
  final storage = ref.watch(storageProvider);
  return AuthService(api, storage);
});

class AuthService {
  final ApiService _api;
  final StorageService _storage;

  AuthService(this._api, this._storage);

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final response = await _api.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    
    await _storage.saveToken(response.data['token']);
    await _storage.saveUserData(response.data['user'].toString());
    return response.data;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _api.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    
    await _storage.saveToken(response.data['token']);
    await _storage.saveUserData(response.data['user'].toString());
    return response.data;
  }

  Future<void> logout() async {
    await _storage.clearAll();
  }
}
