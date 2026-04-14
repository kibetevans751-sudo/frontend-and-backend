import 'user_model.dart';
import 'timber_model.dart';

class Conversation {
  final String id;
  final UserModel participantOne;
  final UserModel participantTwo;
  final TimberModel? timber;
  final Message? lastMessage;
  final int unreadCount;
  final UserModel otherParticipant;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.participantOne,
    required this.participantTwo,
    this.timber,
    this.lastMessage,
    this.unreadCount = 0,
    required this.otherParticipant,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id']?.toString() ?? '',
      participantOne: UserModel.fromJson(json['participant_one']),
      participantTwo: UserModel.fromJson(json['participant_two']),
      timber: json['timber'] != null ? TimberModel.fromJson(json['timber']) : null,
      lastMessage: json['last_message'] != null ? Message.fromJson(json['last_message']) : null,
      unreadCount: json['unread_count'] ?? 0,
      otherParticipant: UserModel.fromJson(json['other_participant']),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }
  
  String get title => timber?.title ?? 'Conversation with ${otherParticipant.fullName}';
}

class Message {
  final String id;
  final String? conversation;
  final UserModel sender;
  final String messageType;
  final String? content;
  final String? attachment;
  final double? offerAmount;
  final bool isRead;
  final DateTime createdAt;

  Message({
    required this.id,
    this.conversation,
    required this.sender,
    required this.messageType,
    this.content,
    this.attachment,
    this.offerAmount,
    this.isRead = false,
    required this.createdAt,
  });

  bool get isTextMessage => messageType == 'text' || messageType == 'TEXT';
  bool get isImageMessage => messageType == 'image';
  bool get isOfferMessage => messageType == 'offer';

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id']?.toString() ?? '',
      conversation: json['conversation']?.toString(),
      sender: UserModel.fromJson(json['sender']),
      messageType: json['message_type'] ?? 'text',
      content: json['content'] ?? json['text'] ?? '',
      attachment: json['attachment'],
      offerAmount: double.tryParse(json['offer_amount']?.toString() ?? ''),
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message_type': messageType,
      'content': content,
      'attachment': attachment,
      'offer_amount': offerAmount,
    };
  }
}
