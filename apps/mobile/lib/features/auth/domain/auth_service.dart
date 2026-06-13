import '../data/auth_repository.dart';
import '../../../core/models/user_model.dart';

class AuthService {
  final IAuthRepository _repository;

  AuthService(this._repository);

  Future<UserModel> register(String name, String email, String password) {
    return _repository.register(name, email, password);
  }

  Future<UserModel> login(String email, String password) {
    return _repository.login(email, password);
  }

  Future<UserModel> getMe() {
    return _repository.getMe();
  }

  Future<void> logout() {
    return _repository.logout();
  }
}