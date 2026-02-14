import '../../domain/models/user.dart';
import '../../domain/repository/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _firebaseAuthDataSource;
  final FirestoreDataSource _firestoreDataSource;
  final LocalDataSource _localDataSource;

  AuthRepositoryImpl(
      this._firebaseAuthDataSource,
      this._firestoreDataSource,
      this._localDataSource,
      );

  @override
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
    String? profileImagePath,
  }) async {
    try {
      // Create user in Firebase Auth
      final user = await _firebaseAuthDataSource.signUp(
        name: name,
        email: email,
        password: password,
      );

      // Create user object with profile image if provided
      final userWithImage = user.copyWith(
        profileImagePath: profileImagePath,
      );

      // Save user to Firestore
      await _firestoreDataSource.saveUser(userWithImage);

      // Save user to local database
      await _localDataSource.saveUser(userWithImage);

      return userWithImage;
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  @override

  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Firebase Auth se login karein
      final user = await _firebaseAuthDataSource.login(
        email: email,
        password: password,
      );

      // 2. Local Database (ObjectBox) mein pehle se majood data check karein
      final existingLocalUser = await _localDataSource.getUser(user.uid);

      // 3. Firestore se baqi data (name, email etc) lein
      final firestoreUser = await _firestoreDataSource.getUser(user.uid);

      // 4. Merge Logic: Firestore ka data lein, lekin image local wali hi rehne dein
      final fullUser = (firestoreUser ?? user).copyWith(
        // Agar local mein image path hai toh wahi use karein, warna null
        profileImagePath: existingLocalUser?.profileImagePath,
      );

      // 5. Firestore par online status update karein
      await _firestoreDataSource.updateUserOnlineStatus(fullUser.uid, true);

      // 6. Local database mein update karein (Ab image path mehfooz rahega)
      await _localDataSource.saveUser(fullUser);

      return fullUser;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }
  @override
  Future<void> logout() async {
    try {
      final userId = _firebaseAuthDataSource.getCurrentUserId();

      if (userId != null) {
        // Update online status to offline
        await _firestoreDataSource.updateUserOnlineStatus(userId, false);
      }

      // Logout from Firebase
      await _firebaseAuthDataSource.logout();

      // Clear local data (optional, depending on requirements)
      // await _localDataSource.clearAllUsers();
    } catch (e) {
      throw Exception('Logout failed: ${e.toString()}');
    }
  }

  @override
  User? getCurrentUser() {
    return _firebaseAuthDataSource.getCurrentUser();
  }

  @override
  String? getCurrentUserId() {
    return _firebaseAuthDataSource.getCurrentUserId();
  }

  @override
  Stream<bool> get authStateChanges {
    return _firebaseAuthDataSource.authStateChanges.map((user) => user != null);
  }
}
