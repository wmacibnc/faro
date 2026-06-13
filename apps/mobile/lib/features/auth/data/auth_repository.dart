import '../../../core/services/http_client.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/models/user_model.dart';

abstract class IAuthRepository {
  Future<UserModel> register(String name, String email, String password);
  Future<UserModel> login(String email, String password);
  Future<UserModel> getMe();
  Future<void> logout();
}

class AuthRepository implements IAuthRepository {
  final HttpClient _httpClient;
  final StorageService _storageService;

  AuthRepository(this._httpClient, this._storageService);

  @override
  Future<UserModel> register(String name, String email, String password) async {
    final response = await _httpClient.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });

    final user = UserModel.fromJson(response.data['user']);
    final token = response.data['token'];
    
    await _storageService.saveToken(token);
    await _storageService.saveUserData(response.data['user']);
    
    return user;
  }

  @override
  Future<UserModel> login(String email, String password) async {
    final response = await _httpClient.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    final user = UserModel.fromJson(response.data['user']);
    final token = response.data['token'];
    
    await _storageService.saveToken(token);
    await _storageService.saveUserData(response.data['user']);
    
    return user;
  }

  @override
  Future<UserModel> getMe() async {
    final response = await _httpClient.get('/auth/me');
    return UserModel.fromJson(response.data['user']);
  }

  @override
  Future<void> logout() async {
    await _storageService.removeToken();
    await _storageService.clearAll();
  }
}