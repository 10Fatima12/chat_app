import '../models/user.dart';

abstract class AuthRepository {
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
    String? profileImagePath,
  });

  Future<User> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  User? getCurrentUser();

  String? getCurrentUserId();

  Stream<bool> get authStateChanges;
}