import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../core/constants/constants.dart';
import '../../domain/models/user.dart';
import '../../domain/models/message.dart';

abstract class FirestoreDataSource {
  Future<void> saveUser(User user);
  Future<User?> getUser(String uid);
  Stream<List<User>> getUsersStream();
  Future<void> updateUserOnlineStatus(String uid, bool isOnline);

  Future<void> sendMessage(Message message);
  Stream<List<Message>> getChatMessages(String userId, String otherUserId);
  Future<Message?> getLastMessage(String userId, String otherUserId);
  Future<void> markMessagesAsRead(String senderId, String receiverId);
}

class FirestoreDataSourceImpl implements FirestoreDataSource {
  final FirebaseFirestore _firestore;

  FirestoreDataSourceImpl(this._firestore);

  @override


  Future<void> saveUser(User user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to save user: ${e.toString()}');
    }
  }

  @override
  Future<User?> getUser(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (!doc.exists) return null;

      return User.fromFirestore(doc.data()!, uid);
    } catch (e) {
      throw Exception('Failed to get user: ${e.toString()}');
    }
  }


  @override
  Stream<List<User>> getUsersStream() {
    print("📡 FIRESTORE: Attempting to listen to users collection...");
    return _firestore
        .collection(AppConstants.usersCollection)
        .orderBy('lastMessageTimestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      print("📩 FIRESTORE: Received snapshot with ${snapshot.docs.length} documents"); // 👈 Ye print check karein
      return snapshot.docs.map((doc) {
        try {
          return User.fromFirestore(doc.data(), doc.id);
        } catch (e) {
          print("❌ ERROR mapping user ${doc.id}: $e"); // 👈 Agar mapping fail hui to yahan pata chalega
          rethrow;
        }
      }).toList();
    });
  }

  @override
  @override
  Future<void> updateUserOnlineStatus(String uid, bool isOnline) async {
    try {
      print("📡 FIRESTORE: Updating status for $uid to $isOnline...");
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update({
        'isOnline': isOnline,
        'lastSeen': DateTime.now().millisecondsSinceEpoch,
      });
      print("✅ FIRESTORE: Status successfully updated!");
    } catch (e) {
      print("❌ FIRESTORE ERROR: Failed to update online status: $e");
    }
  }

  @override
  Future<void> sendMessage(Message message) async {
    try {
      final chatRoomId = Message.getChatRoomId(
        message.senderId,
        message.receiverId,
      );

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatRoomId)
          .collection(AppConstants.messagesCollection)
          .doc(message.messageId)
          .set(message.toFirestore());

      // Update chat room metadata for last message
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatRoomId)
          .set({
        'participants': [message.senderId, message.receiverId],
        'lastMessage': message.messageText,
        'lastMessageTime': message.timestamp.millisecondsSinceEpoch,
        'lastMessageSenderId': message.senderId,
      }, SetOptions(merge: true));

    } catch (e) {
      throw Exception('Failed to send message: ${e.toString()}');
    }
  }

  @override
  Stream<List<Message>> getChatMessages(String userId, String otherUserId) {
    try {
      final chatRoomId = Message.getChatRoomId(userId, otherUserId);
      print("📡 FETCHING FROM PATH: chats/$chatRoomId/messages"); // 🔍 Ye log add karein
      return _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatRoomId)
          .collection(AppConstants.messagesCollection)
          .orderBy('timestamp', descending: true)
          .limit(AppConstants.messagesPerPage)
          .snapshots(includeMetadataChanges: true)
          .map((snapshot) {
        print("🟢 Snapshot received! Docs: ${snapshot.docs.length}");
        return snapshot.docs
            .map((doc) => Message.fromFirestore(doc , userId))
            .toList();
      });
    } catch (e) {
      throw Exception('Failed to get chat messages: ${e.toString()}');
    }
  }

  @override
  Future<Message?> getLastMessage(String userId, String otherUserId) async {
    try {
      final chatRoomId = Message.getChatRoomId(userId, otherUserId);

      final snapshot = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatRoomId)
          .collection(AppConstants.messagesCollection)
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      //return Message.fromFirestore(snapshot.docs.first.data(), userId);
      return Message.fromFirestore(snapshot.docs.first, userId);
    } catch (e) {
      return null; // Return null if no messages exist
    }
  }

  @override
  Future<void> markMessagesAsRead(String senderId, String receiverId) async {
    try {
      final chatRoomId = Message.getChatRoomId(senderId, receiverId);

      final unreadMessages = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatRoomId)
          .collection(AppConstants.messagesCollection)
          .where('receiverId', isEqualTo: receiverId) // 👈 Check karein ke main receiver hoon
          .where('senderId', isEqualTo: senderId)   // 👈 Aur samne wala sender hai
          .where('isRead', isEqualTo: false)
          .get();

      if (unreadMessages.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (var doc in unreadMessages.docs) {
        batch.update(doc.reference, {
          'isRead': true,
          'isDelivered': true,
        });
      }
      await batch.commit();
    } catch (e) {
      print("❌ Error in markMessagesAsRead: $e");
    }
  }}
