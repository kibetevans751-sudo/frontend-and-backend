import 'package:flutter/foundation.dart';
import '../core/services/chat_service.dart';
import '../models/message_model.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  bool _isLoading = false;
  String? _error;
  
  List<Conversation> _conversations = [];
  Map<String, List<Message>> _messages = {}; // Key: Conversation ID

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Conversation> get conversations => _conversations;
  
  List<Message> getMessages(String conversationId) => _messages[conversationId] ?? [];

  Future<void> fetchConversations() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _conversations = await _chatService.getConversations();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMessages(String conversationId) async {
    try {
      final msgs = await _chatService.getMessages(conversationId);
      _messages[conversationId] = msgs;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> sendMessage(String conversationId, String text) async {
    try {
      final Message newMessage = await _chatService.sendMessage(conversationId, text);
      
      // Update local storage
      if (!_messages.containsKey(conversationId)) {
        _messages[conversationId] = [];
      }
      _messages[conversationId]!.insert(0, newMessage); // Assuming list is rendered bottom-up or we can append. Note Django usually sorts by newest first or oldest first.
      // Usually better to fetchMessages again to ensure sync, but optimistic works too.
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<Conversation?> startConversation(String participantId, {String? timberId}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final Conversation newConv = await _chatService.startConversation(
        participantId: participantId,
        timberId: timberId,
      );
      
      // Update local storage
      if (!_conversations.any((c) => c.id == newConv.id)) {
        _conversations.insert(0, newConv);
      }
      
      _isLoading = false;
      notifyListeners();
      return newConv;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
}
