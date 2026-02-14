import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../core/di/dependency_injection.dart';
import '../../domain/models/user.dart';
import '../../domain/usecases/user_usecases.dart';

class UserController extends GetxController {
  // Use cases
  final _fetchUsersUseCase = getIt<FetchUsersUseCase>();
  final _getUserUseCase = getIt<GetUserUseCase>();
  final _updateUserOnlineStatusUseCase = getIt<UpdateUserOnlineStatusUseCase>();
  final _syncUsersUseCase = getIt<SyncUsersUseCase>();

  // Observable states
  final RxList<User> users = <User>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }
  // 2. Filtered users list (Jo UI mein show hogi)
  List<User> get filteredUsers {
    // Ye line Obx ko batayegi ke searchQuery par nazar rakho
    String query = searchQuery.value.toLowerCase();

    if (query.isEmpty) {
      return users;
    }

    return users.where((user) {
      return user.name.toLowerCase().contains(query);
    }).toList();
  }

// 3. Search query update karne ka function
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }
  Future<void> fetchUsers() async { // isay Future banayein taake await use ho sakay
    isLoading.value = true;

    try {
      // 1. 🔥 FORCE CACHE REFRESH:
      // Pehle ek baar server se fresh data mangwaen taake local cache update ho jaye
      await FirebaseFirestore.instance
          .collection('users')
          .get(const GetOptions(source: Source.server));

      print("📡 CACHE REFRESHED: Server data fetched successfully");

      // 2. Ab normal stream listen karein
      _fetchUsersUseCase.execute().listen(
            (userList) {
          print("🔍 FIRESTORE DEBUG: Received ${userList.length} users from Firestore");
          users.value = userList;
          isLoading.value = false;
        },
        onError: (error) {
          print("❌ FIRESTORE ERROR: $error");
          errorMessage.value = error.toString();
          isLoading.value = false;
        },
      );
    } catch (e) {
      print("❌ CACHE REFRESH ERROR: $e");
      // Agar server fetch fail ho jaye, tab bhi stream chala den (offline support ke liye)
      _fetchUsersUseCase.execute().listen((userList) => users.value = userList);
    }
  }
  Future<User?> getUser(String uid) async {
    try {
      return await _getUserUseCase.execute(uid);
    } catch (e) {
      errorMessage.value = e.toString();
      return null;
    }
  }

  Future<void> updateUserOnlineStatus(String uid, bool isOnline) async {
    try {
      await _updateUserOnlineStatusUseCase.execute(uid, isOnline);
    } catch (e) {
      errorMessage.value = e.toString();
    }
  }

  Future<void> syncUsers() async {
    try {
      isLoading.value = true;
      await _syncUsersUseCase.execute();
      isLoading.value = false;
    } catch (e) {
      errorMessage.value = e.toString();
      isLoading.value = false;
    }
  }
}
