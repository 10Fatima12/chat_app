import 'dart:io';
import 'package:chat_app/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_util.dart';
import '../../core/di/dependency_injection.dart';
import '../../domain/models/message.dart';
import '../../domain/models/user.dart';
import '../controllers/auth_controller.dart';
import '../controllers/user_controller.dart';
import '../controllers/chat_controller.dart';
import '../widgets/user_tile.dart';
import '../widgets/loading_widget.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authController = getIt<AuthController>();
  final _userController = getIt<UserController>();
  final _chatController = getIt<ChatController>();

  @override
  void initState() {
    super.initState();
    _authController.onInit();
    _userController.fetchUsers();
    _updateOnlineStatus(true);

  }

  @override
  void dispose() {
    _updateOnlineStatus(false);
    super.dispose();
  }

  Future<void> _updateOnlineStatus(bool isOnline) async {
    final currentUser = _authController.currentUser.value;
    if (currentUser != null) {
      await _userController.updateUserOnlineStatus(currentUser.uid, isOnline);
    }
  }

  void _openChat(User otherUser) {
    Get.to(() => ChatScreen(otherUser: otherUser));
  }

  @override
  @override
  Widget build(BuildContext context) {
    final res = context.responsive;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_authController.currentUser.value != null &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _updateOnlineStatus(true);
      }
    });

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          // ✨ Header Gradient jo AppColors se liya gaya hai
          gradient: AppColors.primaryGradient,
        ),
        child: Stack(
          children: [
            // 🫧 Background Decoration for Interactive Feel
            Positioned(
              top: -50,
              right: -20,
              child: CircleAvatar(
                radius: 100,
                backgroundColor: Colors.white.withOpacity(0.05),
              ),
            ),

            Column(
              children: [
                SizedBox(height: res.topPadding + res.hp(2)),

                // --- Header Section ---
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: res.wp(6)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Chats',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: res.sp(26),
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      _buildProfileAvatar(res),
                    ],
                  ),
                ),

                SizedBox(height: res.hp(3)),

                // --- Glassy Search Bar ---
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: res.wp(6)),
                  child: Container(
                    height: res.hp(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      onChanged: (value) => _userController.updateSearchQuery(value),
                      decoration: InputDecoration(
                        hintText: "Search messages...",
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                        prefixIcon: const Icon(Icons.search, color: Colors.white70),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: res.hp(1.5)),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: res.hp(4)),

                // --- ✨ THE INTERACTIVE CONTAINER (White Gradient) ---
      Expanded(
        child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              // ✨ Smooth & Calm Gradient: Pure white se halka sa "AppColors.background" ki taraf
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.50), // Almost white
                  const Color(0xFFF2F5F9),        // Softest Blue-Grey (Calm feeling)
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(45), // Mazeed rounded for smoothness
                topRight: Radius.circular(45),
              ),
              // 💎 Subtle Glow & Shadow: Bold black ki jagah soft bluish-shadow
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.08),
                  blurRadius: 30,
                  offset: const Offset(0, -10),
                ),
                // Ek inner light shadow jo depth create kare
                BoxShadow(
                  color: Colors.white.withOpacity(0.5),
                  blurRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ],
              // 🧵 Interactive Border: Ek bohat patli line jo edge ko define kare
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 1.5,
              ),
            ),
            child: Column(
                children: [
            // 👆 Grabber Handle: Isko mazeed "Calm" banaya gaya hai
            Container(
            margin: EdgeInsets.only(top: res.hp(2), bottom: res.hp(1)),
        width: res.wp(10),
        height: 4.5,
        decoration: BoxDecoration(
          color: AppColors.textLight.withOpacity(0.3),
          borderRadius: BorderRadius.circular(10),
        ),
      ),

      Expanded(
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(45),
            topRight: Radius.circular(45),
          ),
                      child: Obx(() {
                        final currentUser = _authController.currentUser.value;

                        if (_userController.isLoading.value && _userController.users.isEmpty) {
                          return const LoadingWidget(message: 'Loading users...');
                        }

                        if (currentUser == null) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final displayUsers = _userController.filteredUsers
                            .where((u) => u.uid != currentUser.uid)
                            .toList();

                        if (displayUsers.isEmpty) {
                          return Center(
                            child: Text(
                              _userController.searchQuery.isEmpty ? 'No chats found' : 'No user found',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: res.sp(16)),
                            ),
                          );
                        }

                        return RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: () async => await _userController.syncUsers(),
                          child: ListView.separated(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(res.wp(2), res.hp(2), res.wp(2), res.hp(4)),
                            itemCount: displayUsers.length,
                            separatorBuilder: (context, index) => Padding(
                              padding: EdgeInsets.symmetric(horizontal: res.wp(10)),
                              child: Divider(color: AppColors.borderLight, thickness: 0.8),
                            ),
                            itemBuilder: (context, index) {
                              final otherUser = displayUsers[index];


                              return StreamBuilder<User?>(
                                stream: _chatController.getUserStatusStream(otherUser.uid),
                                builder: (context, userSnapshot) {
                                  final updatedUser = userSnapshot.data ?? otherUser;

                                  return StreamBuilder<Message?>(
                                    stream: _chatController.getLastMessageStream(
                                      currentUser.uid,
                                      otherUser.uid,
                                    ),
                                    builder: (context, msgSnapshot) {
                                      final lastMessage = msgSnapshot.data;

                                      return StreamBuilder<int>(
                                        stream: _chatController.getUnreadCountStream(
                                          otherUser.uid,
                                          currentUser.uid,
                                        ),
                                        builder: (context, countSnapshot) {
                                          final unreadCount = countSnapshot.data ?? 0;

                                          return UserTile(
                                            user: updatedUser,
                                            lastMessageObject: lastMessage,
                                            lastMessageTime: lastMessage?.timestamp,
                                            unreadCount: unreadCount,
                                            currentUserId: currentUser.uid,
                                            onTap: () => _openChat(updatedUser),
                                          );
                                        },
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        );
                      }),
                    ),
                  ),
                ]
            ),
        )),
          ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar(ResponsiveUtil res) {
    return Obx(() {
      final user = _authController.currentUser.value;
      if (user == null) return const SizedBox.shrink();

      final String? path = user.profileImagePath;
      bool fileExists = (path != null && path.isNotEmpty) && File(path).existsSync();

      return GestureDetector(
        onTap: () => Get.to(() => const ProfileScreen()),
        child: Container(
          padding: const EdgeInsets.all(2), // Outer border effect
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
          ),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.accent,
            backgroundImage: fileExists ? FileImage(File(path!)) : null,
            child: !fileExists
                ? Text(
              user.name[0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            )
                : null,
          ),
        ),
      );
    });
  }
}