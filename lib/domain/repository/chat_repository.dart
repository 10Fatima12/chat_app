
import '../models/message.dart';

abstract class ChatRepository {
  Stream<List<Message>> getChatMessagesStream(String userId, String otherUserId);
  Future<List<Message>> getChatMessages(String userId, String otherUserId);
  Future<void> sendMessage(Message message);
  Future<Message?> getLastMessage(String userId, String otherUserId);
  Future<void> markMessagesAsRead(String senderId, String receiverId);
  Future<void> syncPendingMessages();
}