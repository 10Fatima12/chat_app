import 'package:objectbox/objectbox.dart';

@Entity()
class MessageEntity {
  @Id()
  int id = 0;

  @Unique()
  String messageId;

  String senderId;
  String receiverId;
  String messageText;

  @Property(type: PropertyType.date)
  DateTime timestamp;

  bool isSent;
  bool isDelivered;
  bool isRead;
  bool isSentByMe;

  MessageEntity({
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

  // Convert to domain model
  Map<String, dynamic> toMap() {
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

  // Create from domain model
  factory MessageEntity.fromMap(Map<String, dynamic> map) {
    return MessageEntity(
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

  MessageEntity copyWith({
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
    return MessageEntity(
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
}
