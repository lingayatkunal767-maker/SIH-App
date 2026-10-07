// lib/models/chat_ticket.dart
// Represents a support ticket in the live chat system

class ChatTicketModel {
  final String id;
  final String studentId;
  final String? applicationId;
  final String subject;
  final String status; // 'Open' | 'In Progress' | 'Resolved' | 'Closed'
  final String priority; // 'Low' | 'Medium' | 'High' | 'Critical'
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final DateTime lastMessageAt;

  const ChatTicketModel({
    required this.id,
    required this.studentId,
    this.applicationId,
    required this.subject,
    this.status = 'Open',
    this.priority = 'Medium',
    this.assignedTo,
    required this.createdAt,
    this.resolvedAt,
    required this.lastMessageAt,
  });

  factory ChatTicketModel.fromJson(Map<String, dynamic> json) {
    return ChatTicketModel(
      id: json['id'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      applicationId: json['application_id'] as String?,
      subject: json['subject'] as String? ?? '',
      status: json['status'] as String? ?? 'Open',
      priority: json['priority'] as String? ?? 'Medium',
      assignedTo: json['assigned_to'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      resolvedAt: json['resolved_at'] != null
          ? DateTime.tryParse(json['resolved_at'] as String)
          : null,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.tryParse(json['last_message_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'student_id': studentId,
    if (applicationId != null) 'application_id': applicationId,
    'subject': subject,
    'status': status,
    'priority': priority,
    if (assignedTo != null) 'assigned_to': assignedTo,
  };

  bool get isOpen => status == 'Open' || status == 'In Progress';
  bool get isResolved => status == 'Resolved' || status == 'Closed';
}
