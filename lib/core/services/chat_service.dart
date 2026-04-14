import '../constants/api_endpoints.dart';
import 'api_service.dart';
import '../../models/message_model.dart';

class ChatService {
  final ApiService _apiService = ApiService();

  Future<List<Conversation>> getConversations() async {
    final response = await _apiService.get(ApiEndpoints.conversationList);
    if (response.success && response.data != null) {
      // Backend returns wrapped response: {success: true, data: results[] or results}
      // Note: check standard DRF pagination or custom response
      var rawData = response.data;
      dynamic dataToParse;
      
      if (rawData is Map && rawData.containsKey('data')) {
        dataToParse = rawData['data'];
      } else {
        dataToParse = rawData;
      }
      
      List<dynamic> convList = [];
      if (dataToParse is Map && dataToParse.containsKey('results')) {
        convList = dataToParse['results'];
      } else if (dataToParse is List) {
        convList = dataToParse;
      }
      
      return convList.map((json) => Conversation.fromJson(json)).toList();
    }
    throw Exception(response.error ?? 'Failed to load conversations');
  }

  Future<List<Message>> getMessages(String conversationId) async {
    final url = '${ApiEndpoints.conversationList}$conversationId/messages/';
    final response = await _apiService.get(url);
    
    if (response.success && response.data != null) {
      var rawData = response.data;
      dynamic dataToParse;
      
      if (rawData is Map && rawData.containsKey('data')) {
        dataToParse = rawData['data'];
      } else {
        dataToParse = rawData;
      }

      List<dynamic> msgList = [];
      if (dataToParse is Map && dataToParse.containsKey('results')) {
        msgList = dataToParse['results'];
      } else if (dataToParse is List) {
        msgList = dataToParse;
      }
      
      return msgList.map((json) => Message.fromJson(json)).toList();
    }
    throw Exception(response.error ?? 'Failed to load messages');
  }

  Future<Message> sendMessage(String conversationId, String text) async {
    final url = '${ApiEndpoints.conversationList}$conversationId/messages/send/';
    final response = await _apiService.post(url, body: {
      'content': text, // Align with backend 'content' field
      'message_type': 'text',
    });
    
    if (response.success && response.data != null) {
      var rawData = response.data;
      var data = (rawData is Map && rawData.containsKey('data')) ? rawData['data'] : rawData;
      return Message.fromJson(data);
    }
    throw Exception(response.error ?? 'Failed to send message');
  }

  Future<Conversation> startConversation({required String participantId, String? timberId}) async {
    final response = await _apiService.post(ApiEndpoints.conversationCreate, body: {
      'participant_id': int.tryParse(participantId) ?? participantId,
      if (timberId != null) 'timber_id': int.tryParse(timberId) ?? timberId, // Align with backend 'timber_id'
    });
    
    if (response.success && response.data != null) {
      var rawData = response.data;
      var data = (rawData is Map && rawData.containsKey('data')) ? rawData['data'] : rawData;
      return Conversation.fromJson(data);
    }
    throw Exception(response.error ?? 'Failed to start conversation');
  }
}
