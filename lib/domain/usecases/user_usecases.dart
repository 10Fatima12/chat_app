import '../models/user.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../repository/user_repository.dart';

// Fetch Users Use Case
class FetchUsersUseCase {
  final UserRepository _userRepository;

  FetchUsersUseCase(this._userRepository);

  Stream<List<User>> execute() {
    return _userRepository.getUsersStream();
  }
}

// Get User Use Case
class GetUserUseCase {
  final UserRepository _userRepository;

  GetUserUseCase(this._userRepository);

  Future<User?> execute(String uid) async {
    return await _userRepository.getUser(uid);
  }
}

// Update User Online Status Use Case
class UpdateUserOnlineStatusUseCase {
  final UserRepository _userRepository;

  UpdateUserOnlineStatusUseCase(this._userRepository);

  Future<void> execute(String uid, bool isOnline) async {
    await _userRepository.updateUserOnlineStatus(uid, isOnline);
  }
}

// Sync Users Use Case
class SyncUsersUseCase {
  final UserRepository _userRepository;

  SyncUsersUseCase(this._userRepository);

  Future<void> execute() async {
    await _userRepository.syncUsers();
  }
}
