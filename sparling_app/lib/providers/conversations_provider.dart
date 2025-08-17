import 'package:flutter/foundation.dart';
import '../models/conversation.dart';
import '../services/api_service.dart';

class ConversationsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Conversation> _conversations = [];
  bool _isLoading = false;
  String? _error;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load conversations
  Future<void> loadConversations() async {
    _setLoading(true);
    _clearError();
    
    try {
      final conversations = await _apiService.getConversations();
      _conversations = conversations;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Create a new conversation
  Future<Conversation?> createConversation({String? title}) async {
    _setLoading(true);
    _clearError();
    
    try {
      final conversation = await _apiService.createConversation(title: title);
      _conversations.insert(0, conversation); // Add to beginning of list
      notifyListeners();
      return conversation;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Send a message
  Future<bool> sendMessage(int conversationId, String content, {String role = 'user'}) async {
    _clearError();
    
    try {
      await _apiService.createMessage(conversationId, content, role: role);
      
      // Update conversation's message count
      final conversationIndex = _conversations.indexWhere((c) => c.id == conversationId);
      if (conversationIndex != -1) {
        final conversation = _conversations[conversationIndex];
        _conversations[conversationIndex] = conversation.copyWith(
          messageCount: conversation.messageCount + 1,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Get conversation by ID
  Conversation? getConversationById(int id) {
    try {
      return _conversations.firstWhere((conversation) => conversation.id == id);
    } catch (e) {
      return null;
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
