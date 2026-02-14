import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String messageId;
  final String senderId;
  final String receiverId;
  final String messageText;
  final DateTime timestamp;
  final bool isSent;
  final bool isDelivered;
  final bool isRead;
  final bool isSentByMe;

  Message({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
    required this.messageText,
    required this.timestamp,
    this.isSent = false,
    this.isDelivered = false,
    this.isRead = false,
    required this.isSentByMe,
  });

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'receiverId': receiverId,
      'messageText': messageText,
       'timestamp': Timestamp.fromDate(DateTime.now()),
      'isRead': isRead,
      'isDelivered': isDelivered,
    };
  }

  // Create from Firestore
  factory Message.fromFirestore(DocumentSnapshot doc, String currentUserId) {
    final map = doc.data() as Map<String, dynamic>;
    DateTime msgTime;
    if (map['timestamp'] is Timestamp) {
      msgTime = (map['timestamp'] as Timestamp).toDate();
    } else {
      msgTime = DateTime.now();
    }
    return Message(
      messageId: map['messageId'] as String,
      senderId: map['senderId'] as String,
      receiverId: map['receiverId'] as String,
      messageText: map['messageText'] as String,
      timestamp:msgTime,
      isRead: map['isRead'] as bool? ?? false,
      isSent: !doc.metadata.hasPendingWrites,
      isDelivered: map['isDelivered'] as bool? ?? false,
      isSentByMe: map['senderId'] == currentUserId,
    );
  }

  // Convert to local entity map
  Map<String, dynamic> toEntityMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'receiverId': receiverId,
      'messageText': messageText,
      'timestamp': timestamp.toIso8601String(),
      'isSent': isSent,
      'isDelivered': isDelivered,
      'isRead': isRead,
      'isSentByMe': isSentByMe,
    };
  }

  // Create from local entity
  factory Message.fromEntityMap(Map<String, dynamic> map) {
    return Message(
      messageId: map['messageId'] as String,
      senderId: map['senderId'] as String,
      receiverId: map['receiverId'] as String,
      messageText: map['messageText'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      isSent: map['isSent'] as bool? ?? false,
      isDelivered: map['isDelivered'] as bool? ?? false,
      isRead: map['isRead'] as bool? ?? false,
      isSentByMe: map['isSentByMe'] as bool,
    );
  }

  Message copyWith({
    String? messageId,
    String? senderId,
    String? receiverId,
    String? messageText,
    DateTime? timestamp,
    bool? isSent,
    bool? isDelivered,
    bool? isRead,
    bool? isSentByMe,
  }) {
    return Message(
      messageId: messageId ?? this.messageId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      messageText: messageText ?? this.messageText,
      timestamp: timestamp ?? this.timestamp,
      isSent: isSent ?? this.isSent,
      isDelivered: isDelivered ?? this.isDelivered,
      isRead: isRead ?? this.isRead,
      isSentByMe: isSentByMe ?? this.isSentByMe,
    );
  }

  // Get chat room ID
  static String getChatRoomId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Message && other.messageId == messageId;
  }

  @override
  int get hashCode => messageId.hashCode;
}
