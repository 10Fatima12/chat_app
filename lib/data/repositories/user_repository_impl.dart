import 'package:connectivity_plus/connectivity_plus.dart';
import '../../domain/models/user.dart';
import '../../domain/repository/user_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/local_datasource.dart';


class UserRepositoryImpl implements UserRepository {
  final FirestoreDataSource _firestoreDataSource;
  final LocalDataSource _localDataSource;
  final Connectivity _connectivity;

  UserRepositoryImpl(
      this._firestoreDataSource,
      this._localDataSource,
      this._connectivity,
      );

  Future<bool> _isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  @override
  Stream<List<User>> getUsersStream() async* {
    final isOnline = await _isOnline();

    if (isOnline) {
      // If online, listen to Firestore stream
      await for (final users in _firestoreDataSource.getUsersStream()) {
        // Save users to local database
        await _localDataSource.saveUsers(users);
        yield users;
      }
    } else {
      // If offline, return cached users from local database
      final cachedUsers = await _localDataSource.getAllUsers();
      yield cachedUsers;
    }
  }

  @override
  Future<List<User>> getUsers() async {
    try {
      final isOnline = await _isOnline();

      if (isOnline) {
        // Fetch from Firestore if online
        final users = await _firestoreDataSource
            .getUsersStream()
            .first;

        // Cache users locally
        await _localDataSource.saveUsers(users);

        return users;
      } else {
        // Return cached users if offline
        return await _localDataSource.getAllUsers();
      }
    } catch (e) {
      // If Firestore fails, fallback to local cache
      return await _localDataSource.getAllUsers();
    }
  }

  @override
  Future<User?> getUser(String uid) async {
    try {
      final isOnline = await _isOnline();

      if (isOnline) {
        // Fetch from Firestore if online
        final user = await _firestoreDataSource.getUser(uid);

        if (user != null) {
          // Cache user locally
          await _localDataSource.saveUser(user);
        }

        return user;
      } else {
        // Return cached user if offline
        return await _localDataSource.getUser(uid);
      }
    } catch (e) {
      // If Firestore fails, fallback to local cache
      return await _localDataSource.getUser(uid);
    }
  }

  @override
  Future<void> updateUserOnlineStatus(String uid, bool isOnline) async {
    try {
      final online = await _isOnline();

      if (online) {
        await _firestoreDataSource.updateUserOnlineStatus(uid, isOnline);

        // Update local cache
        final user = await _localDataSource.getUser(uid);
        if (user != null) {
          final updatedUser = user.copyWith(
            isOnline: isOnline,
            lastSeen: DateTime.now(),
          );
          await _localDataSource.saveUser(updatedUser);
        }
      }
    } catch (e) {
      // Silently fail if update fails
    }
  }

  @override
  Future<void> syncUsers() async {
    try {
      final isOnline = await _isOnline();

      if (isOnline) {
        // Fetch all users from Firestore
        final users = await _firestoreDataSource.getUsersStream().first;

        // Save to local database
        await _localDataSource.saveUsers(users);
      }
    } catch (e) {
      throw Exception('Failed to sync users: ${e.toString()}');
    }
  }
}
