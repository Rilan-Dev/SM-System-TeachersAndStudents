import 'user.dart';

class Message {
  final int id;
  final User? senderDetails;
  final String messageType;
  final String subject;
  final String content;
  final String priority;
  final String recipientType;
  final bool isRead;
  final bool requiresResponse;
  final bool isSystemGenerated;
  final DateTime? sentAt;
  final DateTime createdAt;

  Message({
    required this.id,
    this.senderDetails,
    required this.messageType,
    required this.subject,
    required this.content,
    required this.priority,
    required this.recipientType,
    required this.isRead,
    required this.requiresResponse,
    required this.isSystemGenerated,
    this.sentAt,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? 0,
      senderDetails: json['sender_details'] != null 
          ? User.fromJson(json['sender_details']) 
          : null,
      messageType: json['message_type'] ?? '',
      subject: json['subject'] ?? '',
      content: json['content'] ?? '',
      priority: json['priority'] ?? 'medium',
      recipientType: json['recipient_type'] ?? '',
      isRead: json['is_read'] ?? false,
      requiresResponse: json['requires_response'] ?? false,
      isSystemGenerated: json['is_system_generated'] ?? false,
      sentAt: json['sent_at'] != null 
          ? DateTime.parse(json['sent_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_details': senderDetails?.toJson(),
      'message_type': messageType,
      'subject': subject,
      'content': content,
      'priority': priority,
      'recipient_type': recipientType,
      'is_read': isRead,
      'requires_response': requiresResponse,
      'is_system_generated': isSystemGenerated,
      'sent_at': sentAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
