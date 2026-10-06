// lib/models/deficiency.dart
// Represents a deficiency / grievance raised against an application from the 'deficiencies' table.

class DeficiencyModel {
  final String id;
  final String applicationId;
  final String documentType;
  final String rejectionReason;
  final String actionRequiredEn;
  final String actionRequiredHi;
  final String? actionRequiredMr;
  final String dueDate;
  final String status; // 'Pending' | 'Resubmitted' | 'Cleared'
  final DateTime? createdAt;

  const DeficiencyModel({
    required this.id,
    required this.applicationId,
    required this.documentType,
    required this.rejectionReason,
    required this.actionRequiredEn,
    required this.actionRequiredHi,
    this.actionRequiredMr,
    required this.dueDate,
    this.status = 'Pending',
    this.createdAt,
  });

  factory DeficiencyModel.fromJson(Map<String, dynamic> json) {
    return DeficiencyModel(
      id: json['id'] as String? ?? '',
      applicationId: json['application_id'] as String? ?? '',
      documentType: json['document_type'] as String? ?? '',
      rejectionReason: json['rejection_reason'] as String? ?? '',
      actionRequiredEn: json['action_required_en'] as String? ?? '',
      actionRequiredHi: json['action_required_hi'] as String? ?? '',
      actionRequiredMr: json['action_required_mr'] as String?,
      dueDate: json['due_date'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'application_id': applicationId,
      'document_type': documentType,
      'rejection_reason': rejectionReason,
      'action_required_en': actionRequiredEn,
      'action_required_hi': actionRequiredHi,
      if (actionRequiredMr != null) 'action_required_mr': actionRequiredMr,
      'due_date': dueDate,
      'status': status,
    };
  }
}
