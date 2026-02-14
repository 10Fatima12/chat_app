
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/di/dependency_injection.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../domain/models/user.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/user_usecases.dart';

class AuthController extends GetxController with WidgetsBindingObserver{
  // Use cases
   final _signUpUseCase = getIt<SignUpUseCase>();
   final _loginUseCase = getIt<LoginUseCase>();
   final _logoutUseCase = getIt<LogoutUseCase>();
   final _getCurrentUserUseCase = getIt<GetCurrentUserUseCase>();
   final _getAuthStateChangesUseCase = getIt<GetAuthStateChangesUseCase>();
   final _firestoreDataSource = getIt<FirestoreDataSource>();
   final RxBool isReady = false.obs; // Naya variable
  // Observable states
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isAuthenticated = false.obs;
// AuthController.dart ke andar
  User? get user => currentUser.value;
  @override
  void onInit() {
    super.onInit();

   //loadCurrentUser();
    _initAuth();
  //checkInitialAuth();
    WidgetsBinding.instance.addObserver(this);
  }
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final uid = currentUser.value?.uid;
    if (uid == null) return;

    print("📱 DEVICE STATE: $state"); // Is log se terminal mein check karein

    if (state == AppLifecycleState.resumed) {
      _firestoreDataSource.updateUserOnlineStatus(uid, true);
    }
    // 🔴 Inactive aur Paused dono par offline karein
    else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _firestoreDataSource.updateUserOnlineStatus(uid, false);
    }
  }
  Future<void> _initAuth() async {
    try {

      final firebaseUser = _getCurrentUserUseCase.execute();
      if (firebaseUser != null) {
        await _loadCurrentUser();
        isAuthenticated.value = true;
      } else {
        isAuthenticated.value = false;
      }
    } catch (e) {
      print("❌ Error in initial check: $e");
    } finally {

      isReady.value = true;
    }

    // 2.
    _getAuthStateChangesUseCase.execute().listen((authenticated) async {

      if (isAuthenticated.value != authenticated) {
        isAuthenticated.value = authenticated;
        if (authenticated) {
          await _loadCurrentUser();
        } else {
          currentUser.value = null;
        }
      }
    });
  }


  Future<void> _loadCurrentUser() async {
    print("🔍 Starting _loadCurrentUser...");

    // 1. Firebase se current authenticated user lein
    final firebaseUser = _getCurrentUserUseCase.execute();

    if (firebaseUser != null) {
      print("🛰️ Firebase User Found: ${firebaseUser.uid}");

      // 2. Local database se user nikalen
      var localUser = await getIt<GetUserUseCase>().execute(firebaseUser.uid);

      if (localUser != null) {
       // await _firestoreDataSource.updateUserOnlineStatus(firebaseUser.uid, true);
        print("✅ Session Restored & Firestore Status set to Online");
        // Local path ke saath merge karein
        currentUser.value = firebaseUser.copyWith(
          profileImagePath: localUser.profileImagePath,
        );
        print("✅ Local Path Restored: ${currentUser.value?.profileImagePath}");
      } else {
        // 🚨 AGAR LOCAL USER NAHI MILA, TOH BHI FIREBASE USER SET KAREIN
        currentUser.value = firebaseUser;
        print("⚠️ No local user found, using direct firebase data for: ${firebaseUser.name}");
      }

      isAuthenticated.value = true;
      currentUser.refresh();

    } else {
      print("❌ No Firebase User logged in.");
      currentUser.value = null;
      isAuthenticated.value = false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    String? profileImagePath,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final user = await _signUpUseCase.execute(
        name: name,
        email: email,
        password: password,
        profileImagePath: profileImagePath,
      );

      currentUser.value = user;
      isAuthenticated.value = true;
      isLoading.value = false;
      await getIt<FirestoreDataSource>().updateUserOnlineStatus(user.uid, true);
      Get.snackbar(
        'Success',
        'Account created successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = e.toString();

      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    }
  }
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final user = await _loginUseCase.execute(
        email: email,
        password: password,
      );

      if (user != null) {
        currentUser.value = user;
        isAuthenticated.value = true;

        // 🔥 YE LINE ADD KARNI HAI: Taake Firestore mein isOnline true ho jaye
        await getIt<FirestoreDataSource>().updateUserOnlineStatus(user.uid, true);

        print("✅ User Online Status Updated for: ${user.name}");
      }

      isLoading.value = false;

      Get.snackbar(
        'Success',
        'Logged in successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = e.toString();
      print("❌ Login Error: $e");

      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    }
  }
  Future<void> logout() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // 1. Pehle Firestore mein status false karein (logout se pehle)
      if (currentUser.value != null) {
        await getIt<FirestoreDataSource>().updateUserOnlineStatus(
            currentUser.value!.uid,
            false
        );
        print("✅ User status set to Offline");
      }

      // 2. Ab logout execute karein
      await _logoutUseCase.execute();

      currentUser.value = null;
      isAuthenticated.value = false;
      isLoading.value = false;

      Get.snackbar(
        'Success',
        'Logged out successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = e.toString();
      print("❌ Logout Error: $e");

      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
  void clearError() {
    errorMessage.value = '';
  }
}
