import '../models/message.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../repository/chat_repository.dart';

// Send Message Use Case
class SendMessageUseCase {
  final ChatRepository _chatRepository;

  SendMessageUseCase(this._chatRepository);

  Future<void> execute(Message message) async {
    await _chatRepository.sendMessage(message);
  }
}

// Listen to Chat Messages Use Case
class ListenToChatMessagesUseCase {
  final ChatRepository _chatRepository;

  ListenToChatMessagesUseCase(this._chatRepository);

  Stream<List<Message>> execute(String userId, String otherUserId) {
    return _chatRepository.getChatMessagesStream(userId, otherUserId);
  }
}

// Get Chat Messages Use Case
class GetChatMessagesUseCase {
  final ChatRepository _chatRepository;

  GetChatMessagesUseCase(this._chatRepository);

  Future<List<Message>> execute(String userId, String otherUserId) async {
    return await _chatRepository.getChatMessages(userId, otherUserId);
  }
}

// Get Last Message Use Case
class GetLastMessageUseCase {
  final ChatRepository _chatRepository;

  GetLastMessageUseCase(this._chatRepository);

  Future<Message?> execute(String userId, String otherUserId) async {
    return await _chatRepository.getLastMessage(userId, otherUserId);
  }
}

// Mark Messages As Read Use Case
class MarkMessagesAsReadUseCase {
  final ChatRepository _chatRepository;

  MarkMessagesAsReadUseCase(this._chatRepository);

  Future<void> execute(String senderId, String receiverId) async {
    await _chatRepository.markMessagesAsRead(senderId, receiverId);
  }
}

// Sync Pending Messages Use Case
class SyncPendingMessagesUseCase {
  final ChatRepository _chatRepository;

  SyncPendingMessagesUseCase(this._chatRepository);

  Future<void> execute() async {
    await _chatRepository.syncPendingMessages();
  }
}
