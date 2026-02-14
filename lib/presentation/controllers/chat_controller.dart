import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../core/di/dependency_injection.dart';
import '../../domain/models/message.dart';
import '../../domain/models/user.dart';
import '../../domain/usecases/chat_usecases.dart';

class ChatController extends GetxController {
  // Use cases
  final _sendMessageUseCase = getIt<SendMessageUseCase>();
  final _listenToChatMessagesUseCase = getIt<ListenToChatMessagesUseCase>();
  final _getLastMessageUseCase = getIt<GetLastMessageUseCase>();
  final _markMessagesAsReadUseCase = getIt<MarkMessagesAsReadUseCase>();
  final _syncPendingMessagesUseCase = getIt<SyncPendingMessagesUseCase>();

  final Uuid _uuid = const Uuid();

  // Observable states
  final RxList<Message> messages = <Message>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSending = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<User?> otherUser = Rx<User?>(null);
  RxBool isDeviceOnline = true.obs;


  @override
  void onInit() {
    super.onInit();

    // 1. Initial Check
    _checkInitialConnectivity();

    // 2. Real-time Listener (Update this part)
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _updateOnlineStatus(results);
    });
  }

  // Initial check ke liye alag function taake sync masla na ho
  Future<void> _checkInitialConnectivity() async {
    List<ConnectivityResult> results = await Connectivity().checkConnectivity();
    _updateOnlineStatus(results);
  }

  void _updateOnlineStatus(List<ConnectivityResult> results) {
    // Check karein ke list mein 'none' ke ilawa kuch hai ya nahi
    bool hasConnection = results.isNotEmpty && !results.contains(ConnectivityResult.none);

    // Sirf tab update karein jab status waqai badla ho
    if (isDeviceOnline.value != hasConnection) {
      isDeviceOnline.value = hasConnection;

      print("🌐 INTERNET STATUS: ${isDeviceOnline.value ? 'ONLINE' : 'OFFLINE'}");

      // Messages ko refresh karein taake UI mein Obx trigger ho
      if (messages.isNotEmpty) {
        messages.refresh();
      }
    }
  }
// ChatController.dart
  Stream<User?> getOtherUserStream(String otherUserId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(otherUserId)
        .snapshots()
        .map((doc) => doc.exists ? User.fromFirestore(doc.data()!, doc.id) : null);
  }
  void listenToChatMessages(String currentUserId, String otherUserId) {
    _listenToChatMessagesUseCase.execute(currentUserId, otherUserId).listen(
          (messageList) {

            messages.assignAll(messageList);
        isLoading.value = false;
      },
    );
  }

  Future<void> sendMessage({required String currentUserId, required String otherUserId,
    required String messageText,
  }) async {
    final timestamp = FieldValue.serverTimestamp();

    try {
      isSending.value = true;

      // 🔍 DEBUG LOGS
      print("🚀 Attempting to send message...");
      print("📝 Sender ID: $currentUserId");
      print("📝 Receiver ID: $otherUserId");

      bool isOtherUserOnline = otherUser.value?.isOnline ?? false;

      // final connectivityResult = await Connectivity().checkConnectivity();
      // // Check karein ke internet hai ya nahi
      // bool hasNet = !connectivityResult.contains(ConnectivityResult.none);

      final message = Message(
        messageId: _uuid.v4(),
        senderId: currentUserId,
        receiverId: otherUserId,
        messageText: messageText,
        timestamp: DateTime.now(),
        isSentByMe: true,
        isSent:false ,
        //isDelivered: false, // 👈 CHANGE THIS TO FALSE
        isRead: false,

      );

      // UseCase call karne se pehle log
      print("📡 Calling Firebase UseCase...");
        _sendMessageUseCase.execute(message);

      // Dono users ke document mein naya timestamp update karein taake list sort ho sake
      final batch = FirebaseFirestore.instance.batch();

      final senderRef = FirebaseFirestore.instance.collection('users').doc(currentUserId);
      final receiverRef = FirebaseFirestore.instance.collection('users').doc(otherUserId);

      batch.update(senderRef, {'lastMessageTimestamp': timestamp});
      batch.update(receiverRef, {'lastMessageTimestamp': timestamp});

        batch.commit();
      print("📌 Sorting timestamps updated for both users");
      print("✅ MESSAGE SENT SUCCESSFULLY!");
      isSending.value = false;
    } catch (e, stacktrace) {
      isSending.value = false;

      // 🔥 YE SABSE ZAROORI HAI: Terminal mein error print hoga
      print("❌ ERROR SENDING MESSAGE: $e");
      print("📂 STACKTRACE: $stacktrace");

      Get.snackbar(
        'Error',
        'Failed: $e', // Taki mobile screen par bhi error nazar aaye
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<Message?> getLastMessage(String currentUserId, String otherUserId) async {
    try {
      return await _getLastMessageUseCase.execute(currentUserId, otherUserId);
    } catch (e) {
      return null;
    }
  }
  // Ye function real-time update karega
  Stream<Message?> getLastMessageStream(String currentUserId, String otherUserId) {
    return _listenToChatMessagesUseCase.execute(currentUserId, otherUserId).map(
          (messageList) => messageList.isNotEmpty ? messageList.first : null,
    );
  }

  Future<void> markMessagesAsRead(String senderId, String receiverId) async {
    try {
      await _markMessagesAsReadUseCase.execute(senderId, receiverId);
    } catch (e) {
      errorMessage.value = e.toString();
    }
  }

  Future<void> syncPendingMessages() async {
    try {
      await _syncPendingMessagesUseCase.execute();
    } catch (e) {
      errorMessage.value = e.toString();
    }
  }

  void setOtherUser(User user) {
    otherUser.value = user;
  }
// ChatController.dart ke andar add karein
  Stream<User?> getUserStatusStream(String uid) {
    print("👂 LISTENING to status stream for UserID: $uid");
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        final user = User.fromFirestore(snapshot.data()!, snapshot.id);
        print("🔔 STREAM UPDATE: ${user.name} is now ${user.isOnline ? 'ONLINE' : 'OFFLINE'}");
        return user;
      }
      print("⚠️ STREAM UPDATE: User document does not exist");
      return null;
    });
  }
  Stream<int> getUnreadCountStream(String senderId, String receiverId) {
    final chatRoomId = Message.getChatRoomId(senderId, receiverId);
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .where('receiverId', isEqualTo: receiverId)
        .where('isRead', isEqualTo: false)
    // .where('senderId', isEqualTo: senderId) // Optional: sirf isi user ke unread dikhane ke liye
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }


  @override
  void onClose() {
    messages.clear();
    otherUser.value = null;
    super.onClose();
  }
}
