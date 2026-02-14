import 'package:objectbox/objectbox.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../core/constants/constants.dart';
import '../../objectbox.g.dart';
import '../models/user_entity.dart';
import '../models/message_entity.dart';
import '../../domain/models/user.dart';
import '../../domain/models/message.dart';

abstract class LocalDataSource {
  Future<void> initialize();

  // User operations
  Future<void> saveUser(User user);
  Future<void> saveUsers(List<User> users);
  Future<User?> getUser(String uid);
  Future<List<User>> getAllUsers();
  Future<void> deleteUser(String uid);
  Future<void> clearAllUsers();

  // Message operations
  Future<void> saveMessage(Message message);
  Future<void> saveMessages(List<Message> messages);
  Future<List<Message>> getChatMessages(String userId, String otherUserId);
  Future<Message?> getLastMessage(String userId, String otherUserId);
  Future<void> updateMessageStatus(String messageId, {
    bool? isSent,
    bool? isDelivered,
    bool? isRead,
  });
  Future<List<Message>> getPendingMessages();
  Future<void> clearChatMessages(String userId, String otherUserId);
}

class LocalDataSourceImpl implements LocalDataSource {
  Store? _store;
  Box<UserEntity>? _userBox;
  Box<MessageEntity>? _messageBox;

  @override
  Future<void> initialize() async {
    if (_store != null) return;

    try {
      final dir = await getApplicationDocumentsDirectory();
      final storePath = '${dir.path}/${AppConstants.objectBoxStoreName}';

      // Create ObjectBox store
      _store = await openStore(directory: storePath);
      _userBox = _store!.box<UserEntity>();
      _messageBox = _store!.box<MessageEntity>();
    } catch (e) {
      throw Exception('Failed to initialize local database: ${e.toString()}');
    }
  }

  void _ensureInitialized() {
    if (_store == null || _userBox == null || _messageBox == null) {
      throw Exception('Local database not initialized. Call initialize() first.');
    }
  }

  // User operations
  @override
  Future<void> saveUser(User user) async {
    _ensureInitialized();

    try {
      // Check if user already exists
      final query = _userBox!
          .query(UserEntity_.uid.equals(user.uid))
          .build();
      final existingUser = query.findFirst();
      query.close();

      final userEntity = UserEntity(
        uid: user.uid,
        name: user.name,
        email: user.email,
        profileImagePath: user.profileImagePath,
        createdAt: user.createdAt,
        isOnline: user.isOnline,
        lastSeen: user.lastSeen,
      );

      if (existingUser != null) {
        userEntity.id = existingUser.id;
      }

      _userBox!.put(userEntity);
    } catch (e) {
      throw Exception('Failed to save user locally: ${e.toString()}');
    }
  }

  @override
  Future<void> saveUsers(List<User> users) async {
    _ensureInitialized();

    try {
      for (var user in users) {
        await saveUser(user);
      }
    } catch (e) {
      throw Exception('Failed to save users locally: ${e.toString()}');
    }
  }

  @override
  Future<User?> getUser(String uid) async {
    _ensureInitialized();

    try {
      final query = _userBox!
          .query(UserEntity_.uid.equals(uid))
          .build();
      final userEntity = query.findFirst();
      query.close();

      if (userEntity == null) return null;

      return User.fromEntityMap(userEntity.toMap());
    } catch (e) {
      throw Exception('Failed to get user locally: ${e.toString()}');
    }
  }

  @override
  Future<List<User>> getAllUsers() async {
    _ensureInitialized();

    try {
      final userEntities = _userBox!.getAll();
      return userEntities.map((e) => User.fromEntityMap(e.toMap())).toList();
    } catch (e) {
      throw Exception('Failed to get all users locally: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteUser(String uid) async {
    _ensureInitialized();

    try {
      final query = _userBox!
          .query(UserEntity_.uid.equals(uid))
          .build();
      final userEntity = query.findFirst();
      query.close();

      if (userEntity != null) {
        _userBox!.remove(userEntity.id);
      }
    } catch (e) {
      throw Exception('Failed to delete user locally: ${e.toString()}');
    }
  }

  @override
  Future<void> clearAllUsers() async {
    _ensureInitialized();

    try {
      _userBox!.removeAll();
    } catch (e) {
      throw Exception('Failed to clear users locally: ${e.toString()}');
    }
  }

  // Message operations
  @override
  Future<void> saveMessage(Message message) async {
    _ensureInitialized();

    try {
      final query = _messageBox!
          .query(MessageEntity_.messageId.equals(message.messageId))
          .build();
      final existingMessage = query.findFirst();
      query.close();

      final messageEntity = MessageEntity(
        messageId: message.messageId,
        senderId: message.senderId,
        receiverId: message.receiverId,
        messageText: message.messageText,
        timestamp: message.timestamp,
        isSent: message.isSent,
        isDelivered: message.isDelivered,
        isRead: message.isRead,
        isSentByMe: message.isSentByMe,
      );

      if (existingMessage != null) {
        messageEntity.id = existingMessage.id;
      }

      _messageBox!.put(messageEntity);
    } catch (e) {
      throw Exception('Failed to save message locally: ${e.toString()}');
    }
  }

  @override
  Future<void> saveMessages(List<Message> messages) async {
    _ensureInitialized();

    try {
      for (var message in messages) {
        await saveMessage(message);
      }
    } catch (e) {
      throw Exception('Failed to save messages locally: ${e.toString()}');
    }
  }

  @override
  Future<List<Message>> getChatMessages(String userId, String otherUserId) async {
    _ensureInitialized();

    try {
      final query = _messageBox!
          .query(
          (MessageEntity_.senderId.equals(userId) &
          MessageEntity_.receiverId.equals(otherUserId)) |
          (MessageEntity_.senderId.equals(otherUserId) &
          MessageEntity_.receiverId.equals(userId))
      )
          .order(MessageEntity_.timestamp, flags: Order.descending)
          .build();

      final messageEntities = query.find();
      query.close();

      return messageEntities
          .map((e) => Message.fromEntityMap(e.toMap()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get chat messages locally: ${e.toString()}');
    }
  }

  @override
  Future<Message?> getLastMessage(String userId, String otherUserId) async {
    _ensureInitialized();

    try {
      final messages = await getChatMessages(userId, otherUserId);
      return messages.isNotEmpty ? messages.first : null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> updateMessageStatus(
      String messageId, {
        bool? isSent,
        bool? isDelivered,
        bool? isRead,
      }) async {
    _ensureInitialized();

    try {
      final query = _messageBox!
          .query(MessageEntity_.messageId.equals(messageId))
          .build();
      final messageEntity = query.findFirst();
      query.close();

      if (messageEntity != null) {
        if (isSent != null) messageEntity.isSent = isSent;
        if (isDelivered != null) messageEntity.isDelivered = isDelivered;
        if (isRead != null) messageEntity.isRead = isRead;

        _messageBox!.put(messageEntity);
      }
    } catch (e) {
      throw Exception('Failed to update message status locally: ${e.toString()}');
    }
  }

  @override
  Future<List<Message>> getPendingMessages() async {
    _ensureInitialized();

    try {
      final query = _messageBox!
          .query(MessageEntity_.isSent.equals(false))
          .build();
      final messageEntities = query.find();
      query.close();

      return messageEntities
          .map((e) => Message.fromEntityMap(e.toMap()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pending messages: ${e.toString()}');
    }
  }

  @override
  Future<void> clearChatMessages(String userId, String otherUserId) async {
    _ensureInitialized();

    try {
      final query = _messageBox!
          .query(
          (MessageEntity_.senderId.equals(userId) &
          MessageEntity_.receiverId.equals(otherUserId)) |
          (MessageEntity_.senderId.equals(otherUserId) &
          MessageEntity_.receiverId.equals(userId))
      )
          .build();

      final messageEntities = query.find();
      query.close();

      for (var entity in messageEntities) {
        _messageBox!.remove(entity.id);
      }
    } catch (e) {
      throw Exception('Failed to clear chat messages: ${e.toString()}');
    }
  }

  void dispose() {
    _store?.close();
  }
}
