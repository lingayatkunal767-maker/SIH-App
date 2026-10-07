// lib/models/chat_message.dart
// Represents a message in the live support chat

class ChatMessageModel {
  final String id;
  final String ticketId;
  final String senderId;
  final String senderRole; // 'student' | 'admin' | 'jago_bot'
  final String content;
  final String? contentHi;
  final String? contentMr;
  final String? attachmentUrl;
  final bool isRead;
  final DateTime sentAt;

  const ChatMessageModel({
    required this.id,
    required this.ticketId,
    required this.senderId,
    required this.senderRole,
    required this.content,
    this.contentHi,
    this.contentMr,
    this.attachmentUrl,
    this.isRead = false,
    required this.sentAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String? ?? '',
      ticketId: json['ticket_id'] as String? ?? '',
      senderId: json['sender_id'] as String? ?? '',
      senderRole: json['sender_role'] as String? ?? 'student',
      content: json['content'] as String? ?? '',
      contentHi: json['content_hi'] as String?,
      contentMr: json['content_mr'] as String?,
      attachmentUrl: json['attachment_url'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      sentAt: json['sent_at'] != null
          ? DateTime.tryParse(json['sent_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_id': ticketId,
    'sender_id': senderId,
    'sender_role': senderRole,
    'content': content,
    if (contentHi != null) 'content_hi': contentHi,
    if (contentMr != null) 'content_mr': contentMr,
    if (attachmentUrl != null) 'attachment_url': attachmentUrl,
    'is_read': isRead,
    'sent_at': sentAt.toIso8601String(),
  };

  bool get isFromStudent => senderRole == 'student';
  bool get isFromBot => senderRole == 'jago_bot';
  bool get isFromAdmin => senderRole == 'admin';
}
