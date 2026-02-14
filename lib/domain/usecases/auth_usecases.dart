import '../models/user.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../repository/auth_repository.dart';

// Sign Up Use Case
class SignUpUseCase {
  final AuthRepository _authRepository;

  SignUpUseCase(this._authRepository);

  Future<User> execute({
    required String name,
    required String email,
    required String password,
    String? profileImagePath,
  }) async {
    return await _authRepository.signUp(
      name: name,
      email: email,
      password: password,
      profileImagePath: profileImagePath,
    );
  }
}

// Login Use Case
class LoginUseCase {
  final AuthRepository _authRepository;

  LoginUseCase(this._authRepository);

  Future<User> execute({
    required String email,
    required String password,
  }) async {
    return await _authRepository.login(
      email: email,
      password: password,
    );
  }
}

// Logout Use Case
class LogoutUseCase {
  final AuthRepository _authRepository;

  LogoutUseCase(this._authRepository);

  Future<void> execute() async {
    await _authRepository.logout();
  }
}

// Get Current User Use Case
class GetCurrentUserUseCase {
  final AuthRepository _authRepository;

  GetCurrentUserUseCase(this._authRepository);

  User? execute() {
    return _authRepository.getCurrentUser();
  }
}

// Get Auth State Changes Use Case
class GetAuthStateChangesUseCase {
  final AuthRepository _authRepository;

  GetAuthStateChangesUseCase(this._authRepository);

  Stream<bool> execute() {
    return _authRepository.authStateChanges;
  }
}
