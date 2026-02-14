import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/message.dart';
import '../../domain/repository/chat_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/local_datasource.dart';



class ChatRepositoryImpl implements ChatRepository {
  final FirestoreDataSource _firestoreDataSource;
  final LocalDataSource _localDataSource;
  final Connectivity _connectivity;
  final Uuid _uuid = const Uuid();

  ChatRepositoryImpl(
      this._firestoreDataSource,
      this._localDataSource,
      this._connectivity,
      );

  Future<bool> _isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  @override

  // Ye function sirf tab chale jab message mera nahi hai aur delivered nahi hai
  Stream<List<Message>> getChatMessagesStream(String userId, String otherUserId) {
    return _firestoreDataSource.getChatMessages(userId, otherUserId).map((messages) {
      for (var message in messages) {
        // 🔵 LOGIC: Agar message MUJHE mila hai aur abhi tak delivered nahi dikha raha
        if (message.receiverId == userId && !message.isDelivered) {
          _markAsDelivered(message.messageId, userId, otherUserId);
        }
      }
      _localDataSource.saveMessages(messages);
      return messages;
    });
  }

// ⚠️ Ensure karein ke ye sirf 'isDelivered' update kare
  Future<void> _markAsDelivered(String messageId, String myId, String otherId) async {
    final chatRoomId = Message.getChatRoomId(myId, otherId);
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .update({
      'isDelivered': true,

    });
  }

  @override
  Future<List<Message>> getChatMessages(
      String userId,
      String otherUserId,
      ) async {
    try {
      final isOnline = await _isOnline();

      if (isOnline) {
        // Fetch from Firestore if online
        final messages = await _firestoreDataSource
            .getChatMessages(userId, otherUserId)
            .first;

        // Cache messages locally
        await _localDataSource.saveMessages(messages);

        return messages;
      } else {
        // Return cached messages if offline
        return await _localDataSource.getChatMessages(userId, otherUserId);
      }
    } catch (e) {
      // If Firestore fails, fallback to local cache
      return await _localDataSource.getChatMessages(userId, otherUserId);
    }
  }

  @override
  Future<void> sendMessage(Message message) async {
    try {
      // Save message to local database immediately
      await _localDataSource.saveMessage(message);

      final isOnline = await _isOnline();

      if (isOnline) {
        // Send to Firestore if online
        await _firestoreDataSource.sendMessage(message);

        // Update message status as sent
        await _localDataSource.updateMessageStatus(
          message.messageId,
          isSent: true,
          isDelivered: false,
        );
      } else {
        // Mark as pending if offline
        await _localDataSource.updateMessageStatus(
          message.messageId,
          isSent: false,
        );
      }
    } catch (e) {
      throw Exception('Failed to send message: ${e.toString()}');
    }
  }

  @override
  Future<Message?> getLastMessage(String userId, String otherUserId) async {
    try {
      final isOnline = await _isOnline();

      if (isOnline) {
        // Fetch from Firestore if online
        final message = await _firestoreDataSource.getLastMessage(
          userId,
          otherUserId,
        );

        if (message != null) {
          // Cache message locally
          await _localDataSource.saveMessage(message);
        }

        return message;
      } else {
        // Return cached message if offline
        return await _localDataSource.getLastMessage(userId, otherUserId);
      }
    } catch (e) {
      // If Firestore fails, fallback to local cache
      return await _localDataSource.getLastMessage(userId, otherUserId);
    }
  }

  @override
  Future<void> markMessagesAsRead(String senderId, String receiverId) async {
    try {
      final isOnline = await _isOnline();

      if (isOnline) {
        await _firestoreDataSource.markMessagesAsRead(senderId, receiverId);
      }
    } catch (e) {
      // Silently fail if marking as read fails
    }
  }

  @override
  Future<void> syncPendingMessages() async {
    try {
      final isOnline = await _isOnline();

      if (!isOnline) return;

      // Get all pending messages
      final pendingMessages = await _localDataSource.getPendingMessages();

      // Send each pending message
      for (final message in pendingMessages) {
        try {
          await _firestoreDataSource.sendMessage(message);

          // Update message status
          await _localDataSource.updateMessageStatus(
            message.messageId,
            isSent: true,
            isDelivered: false,
          );
        } catch (e) {
          // Continue with next message if one fails
          continue;
        }
      }
    } catch (e) {
      throw Exception('Failed to sync pending messages: ${e.toString()}');
    }
  }
}
