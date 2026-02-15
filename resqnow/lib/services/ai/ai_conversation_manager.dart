import '../../models/chat_message.dart';
import 'ai_conversation_offline.dart';
import 'ai_conversation_online.dart';

class AiConversationManager {
  AiConversationManager({
    bool? isOnlineAvailable,
  }) : isOnlineAvailable = isOnlineAvailable ?? true;

  // For now, check a bool flag - later this can check actual connectivity
  bool isOnlineAvailable;

  /// Gets AI reply using online service if available, otherwise falls back to offline
  /// 
  /// [input] - The user's message
  /// [history] - Previous chat messages for context
  Future<String> getReply(String input, List<ChatMessage> history) async {
    if (isOnlineAvailable) {
      try {
        // Use online AI with full chat history
        return await AiConversationOnline().getReply(input, history);
      } catch (e) {
        // If online fails, fall back to offline
        print('Online AI failed, falling back to offline: $e');
        return await OfflineAiConversation().getReply(input);
      }
    } else {
      // Use offline AI (doesn't need history)
      return await OfflineAiConversation().getReply(input);
    }
  }

  // Legacy method for compatibility with existing chat system
  Future<ChatMessage> respond(String prompt, [List<ChatMessage>? history]) async {
    final reply = await getReply(prompt, history ?? []);
    return ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: reply,
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  /// Toggle online/offline mode
  void setOnlineMode(bool enabled) {
    isOnlineAvailable = enabled;
  }

  /// Check current mode
  String get currentMode => isOnlineAvailable ? 'Online' : 'Offline';
}
