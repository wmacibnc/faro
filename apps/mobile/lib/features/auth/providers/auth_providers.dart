import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart';

enum AuthStatus { initial, loading, authenticated, error }

class AuthState {
  final AuthStatus status;
  final String? error;
  final Map<String, dynamic>? user;

  const AuthState({this.status = AuthStatus.initial, this.error, this.user});

  AuthState copyWith({AuthStatus? status, String? error, Map<String, dynamic>? user}) {
    return AuthState(
      status: status ?? this.status,
      error: error,
      user: user ?? this.user,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState());

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final data = await _authService.login(email, password);
      state = state.copyWith(status: AuthStatus.authenticated, user: data['user']);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, error: e.toString());
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final data = await _authService.register(name, email, password);
      state = state.copyWith(status: AuthStatus.authenticated, user: data['user']);
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AuthState();
  }
}
