import 'package:chat_app/presentation/screens/profile_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/responsive_util.dart';
import '../../core/di/dependency_injection.dart';
import '../../domain/models/user.dart';
import '../../domain/models/message.dart';
import '../controllers/auth_controller.dart';
import '../controllers/chat_controller.dart';
import '../widgets/message_bubble.dart';
import '../widgets/loading_widget.dart';
import 'dart:io';

class ChatScreen extends StatefulWidget {
  final User otherUser;

  const ChatScreen({
    Key? key,
    required this.otherUser,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _authController = getIt<AuthController>();
  final _chatController = getIt<ChatController>();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  // Worker reference taake memory leak na ho
  Worker? _messageWorker;

  @override
  void initState() {
    super.initState();


    _chatController.setOtherUser(widget.otherUser);

    final String? myUid = _authController.currentUser.value?.uid ??
        FirebaseAuth.instance.currentUser?.uid;

    if (myUid != null) {
      // 1. Messages listen karna shuru karein
      _chatController.listenToChatMessages(myUid, widget.otherUser.uid);

      // 2. Chat khulte hi purane messages read mark karein
      _chatController.markMessagesAsRead(widget.otherUser.uid, myUid);

      // 3. ✅ GetX Worker: Jab bhi naya message aaye, ye check karega
      _messageWorker = ever(_chatController.messages, (List<Message> messages) {
        if (messages.isNotEmpty) {
          // Check karein kya koi aisa message hai jo maine receive kiya aur unread hai
          bool hasUnread = messages.any((m) => !m.isRead && m.receiverId == myUid);
          if (hasUnread) {
            _chatController.markMessagesAsRead(widget.otherUser.uid, myUid);
          }
        }
      });
    }
  }

  Future<void> _sendMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) return;

    String? myUid = _authController.currentUser.value?.uid ??
        FirebaseAuth.instance.currentUser?.uid;

    if (myUid == null) {
      Get.snackbar("Error", "Please login again");
      return;
    }

    _messageController.clear();

      _chatController.sendMessage(
      currentUserId: myUid,
      otherUserId: widget.otherUser.uid,
      messageText: messageText,
    );

    if (_scrollController.hasClients) {
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _messageWorker?.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            _buildProfileImage(responsive),
            SizedBox(width: responsive.wp(3)),
            _buildUserInfo(responsive),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (_chatController.isLoading.value && _chatController.messages.isEmpty) {
                return const LoadingWidget(message: 'Loading messages...');
              }

              final messages = _chatController.messages;

              if (messages.isEmpty) {
                return _buildEmptyState(responsive);
              }

              return ListView.builder(
                controller: _scrollController,
                reverse: true,
                padding: EdgeInsets.symmetric(vertical: responsive.hp(1)),
                itemCount: messages.length,
                itemBuilder: (context, index) =>
                    MessageBubble(message: messages[index]),
              );
            }),
          ),
          _buildMessageInput(responsive),
        ],
      ),
    );
  }
  Widget _buildProfileImage(ResponsiveUtil responsive) {
    final String? path = widget.otherUser.profileImagePath;

    final bool canShowImage = path != null &&
        path.isNotEmpty &&
        File(path).existsSync();

    // 1. Clickable banany ke liye GestureDetector add kiya
    return GestureDetector(
      onTap: () {
        // 2. ProfileScreen par bhejne ka logic
        // Yahan hum 'widget.otherUser' pass kar rahy hain taake screen ko pata ho kiski profile dikhani hai
              Get.to(() => const ProfileScreen()
        );
      },
      child: CircleAvatar(
        radius: responsive.wp(5),
        backgroundColor: canShowImage ? AppColors.primary : Colors.grey, // Dynamic color

        // CASE C: Image dikhao agar file hai
        backgroundImage: canShowImage
            ? FileImage(File(path))
            : null,

        // CASE A & B: Letter dikhao agar image nahi hai ya dusri device hai
        child: !canShowImage
            ? Text(
          widget.otherUser.name.isNotEmpty
              ? widget.otherUser.name[0].toUpperCase()
              : "?",
          style: TextStyle(
            fontSize: responsive.sp(16),
            fontWeight: FontWeight.bold,
            color: AppColors.textWhite,
          ),
        )
            : null,
      ),
    );
  }
  Widget _buildUserInfo(ResponsiveUtil responsive) {
    return Expanded(
      child: StreamBuilder<User?>(
        // 📡 Yahan hum doosre user ki ID ko stream kar rahe hain
        stream: _chatController.getUserStatusStream(widget.otherUser.uid),
        builder: (context, snapshot) {
          // Agar data nahi aaya to purana widget wala data dikhayein
          final user = snapshot.data ?? widget.otherUser;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: TextStyle(fontSize: responsive.sp(16), fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                user.isOnline ? 'Online' : 'Offline',
                style: TextStyle(
                  fontSize: responsive.sp(12),
                  // 🟢 Online hai to Green, Offline hai to Grey
                  color: user.isOnline ? AppColors.online : AppColors.textLight,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(ResponsiveUtil responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: responsive.wp(20), color: AppColors.textSecondary),
          SizedBox(height: responsive.hp(2)),
          Text('No messages yet', style: TextStyle(fontSize: responsive.sp(16), color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildMessageInput(ResponsiveUtil responsive) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: responsive.wp(4), vertical: responsive.hp(1)),
      decoration: BoxDecoration(color: AppColors.cardBackground, boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))
      ]),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: responsive.wp(4)),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(responsive.wp(6))),
                child: TextField(
                  controller: _messageController,
                  maxLines: null,
                  decoration: InputDecoration(hintText: AppConstants.messageHint, border: InputBorder.none),
                ),
              ),
            ),
            SizedBox(width: responsive.wp(2)),
            Obx(() => CircleAvatar(
              backgroundColor: AppColors.primary,
              child: IconButton(
                icon: _chatController.isSending.value
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send, color: Colors.white),
                onPressed: _chatController.isSending.value ? null : _sendMessage,
              ),
            )),
          ],
        ),
      ),
    );
  }
}