// lib/models/notification.dart
// Full notification model with realtime support

class AppNotificationModel {
  final String id;
  final String studentId;
  final String? applicationId;
  final String title;
  final String? titleHi;
  final String? titleMr;
  final String message;
  final String? messageHi;
  final String? messageMr;
  final String type; // 'info' | 'success' | 'warning' | 'alert' | 'payment' | 'document' | 'deficiency'
  final String? actionType; // 'open_application' | 'upload_document' | 'view_payment'
  final Map<String, dynamic>? actionPayload;
  final bool isRead;
  final bool isPushed;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.studentId,
    this.applicationId,
    required this.title,
    this.titleHi,
    this.titleMr,
    required this.message,
    this.messageHi,
    this.messageMr,
    required this.type,
    this.actionType,
    this.actionPayload,
    this.isRead = false,
    this.isPushed = false,
    required this.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['id'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      applicationId: json['application_id'] as String?,
      title: json['title'] as String? ?? '',
      titleHi: json['title_hi'] as String?,
      titleMr: json['title_mr'] as String?,
      message: json['message'] as String? ?? '',
      messageHi: json['message_hi'] as String?,
      messageMr: json['message_mr'] as String?,
      type: json['type'] as String? ?? 'info',
      actionType: json['action_type'] as String?,
      actionPayload: json['action_payload'] as Map<String, dynamic>?,
      isRead: json['is_read'] as bool? ?? false,
      isPushed: json['is_pushed'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'student_id': studentId,
    if (applicationId != null) 'application_id': applicationId,
    'title': title,
    if (titleHi != null) 'title_hi': titleHi,
    if (titleMr != null) 'title_mr': titleMr,
    'message': message,
    if (messageHi != null) 'message_hi': messageHi,
    if (messageMr != null) 'message_mr': messageMr,
    'type': type,
    if (actionType != null) 'action_type': actionType,
    if (actionPayload != null) 'action_payload': actionPayload,
    'is_read': isRead,
    'is_pushed': isPushed,
    'created_at': createdAt.toIso8601String(),
  };

  AppNotificationModel copyWith({bool? isRead}) => AppNotificationModel(
    id: id,
    studentId: studentId,
    applicationId: applicationId,
    title: title,
    titleHi: titleHi,
    titleMr: titleMr,
    message: message,
    messageHi: messageHi,
    messageMr: messageMr,
    type: type,
    actionType: actionType,
    actionPayload: actionPayload,
    isRead: isRead ?? this.isRead,
    isPushed: isPushed,
    createdAt: createdAt,
  );

  /// Localized title based on language code (EN/HI/MR)
  String localizedTitle(String langCode) {
    if (langCode == 'HI' && titleHi != null) return titleHi!;
    if (langCode == 'MR' && titleMr != null) return titleMr!;
    return title;
  }

  String localizedMessage(String langCode) {
    if (langCode == 'HI' && messageHi != null) return messageHi!;
    if (langCode == 'MR' && messageMr != null) return messageMr!;
    return message;
  }
}
