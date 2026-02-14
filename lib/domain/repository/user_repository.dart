import '../models/user.dart';

abstract class UserRepository {
  Stream<List<User>> getUsersStream();
  Future<List<User>> getUsers();
  Future<User?> getUser(String uid);
  Future<void> updateUserOnlineStatus(String uid, bool isOnline);
  Future<void> syncUsers();
}