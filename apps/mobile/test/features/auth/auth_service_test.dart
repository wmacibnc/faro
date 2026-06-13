import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:faro/features/auth/data/auth_repository.dart';
import 'package:faro/features/auth/domain/auth_service.dart';
import 'package:faro/core/models/user_model.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

void main() {
  late AuthService authService;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    authService = AuthService(mockRepository);
  });

  group('AuthService', () {
    final testUser = UserModel(
      id: '1',
      name: 'Test User',
      email: 'test@example.com',
      createdAt: DateTime.now(),
    );

    test('login should return user when credentials are valid', () async {
      when(() => mockRepository.login('test@example.com', 'password123'))
          .thenAnswer((_) async => testUser);

      final user = await authService.login('test@example.com', 'password123');

      expect(user, equals(testUser));
      verify(() => mockRepository.login('test@example.com', 'password123'))
          .called(1);
    });

    test('register should return user when data is valid', () async {
      when(() => mockRepository.register('Test User', 'test@example.com', 'password123'))
          .thenAnswer((_) async => testUser);

      final user = await authService.register('Test User', 'test@example.com', 'password123');

      expect(user, equals(testUser));
      verify(() => mockRepository.register('Test User', 'test@example.com', 'password123'))
          .called(1);
    });

    test('logout should call repository logout', () async {
      when(() => mockRepository.logout()).thenAnswer((_) async {});

      await authService.logout();

      verify(() => mockRepository.logout()).called(1);
    });
  });
}