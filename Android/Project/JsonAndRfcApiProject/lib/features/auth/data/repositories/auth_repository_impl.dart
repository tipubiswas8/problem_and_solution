import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<User> login(String email, String password) async {
    // API call simulate
    await Future.delayed(const Duration(seconds: 1));

    return User(name: 'Tipu', email: email);
  }
}