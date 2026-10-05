// lib/models/application.dart
// Represents a scholarship application from the 'applications' table.

class ApplicationModel {
  final String id;
  final String studentId;
  final String schemeCode;
  final String? instituteId;
  final String status; // 'Draft' | 'Submitted' | 'Under Verification' | 'Sanctioned' | 'Disbursed' | 'Exception' | 'Rejected'
  final int currentStage; // 1 to 4
  final int healthScore; // 0 to 100
  final double sanctionedAmount;
  final String? sanctionOrderNo;
  final String? flaggedException;
  final String legacySource;
  final DateTime? submittedAt;
  final DateTime? verifiedAt;
  final DateTime? sanctionedAt;
  final DateTime? disbursedAt;

  const ApplicationModel({
    required this.id,
    required this.studentId,
    required this.schemeCode,
    this.instituteId,
    required this.status,
    this.currentStage = 1,
    this.healthScore = 100,
    this.sanctionedAmount = 0,
    this.sanctionOrderNo,
    this.flaggedException,
    this.legacySource = 'NSP',
    this.submittedAt,
    this.verifiedAt,
    this.sanctionedAt,
    this.disbursedAt,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      schemeCode: json['scheme_code'] as String? ?? '',
      instituteId: json['institute_id'] as String?,
      status: json['status'] as String? ?? 'Draft',
      currentStage: (json['current_stage'] as num?)?.toInt() ?? 1,
      healthScore: (json['health_score'] as num?)?.toInt() ?? 100,
      sanctionedAmount: (json['sanctioned_amount'] as num?)?.toDouble() ?? 0,
      sanctionOrderNo: json['sanction_order_no'] as String?,
      flaggedException: json['flagged_exception'] as String?,
      legacySource: json['legacy_source'] as String? ?? 'NSP',
      submittedAt: json['submitted_at'] != null
          ? DateTime.tryParse(json['submitted_at'] as String)
          : null,
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'] as String)
          : null,
      sanctionedAt: json['sanctioned_at'] != null
          ? DateTime.tryParse(json['sanctioned_at'] as String)
          : null,
      disbursedAt: json['disbursed_at'] != null
          ? DateTime.tryParse(json['disbursed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'scheme_code': schemeCode,
      if (instituteId != null) 'institute_id': instituteId,
      'status': status,
      'current_stage': currentStage,
      'health_score': healthScore,
      'sanctioned_amount': sanctionedAmount,
      if (sanctionOrderNo != null) 'sanction_order_no': sanctionOrderNo,
      if (flaggedException != null) 'flagged_exception': flaggedException,
      'legacy_source': legacySource,
      if (submittedAt != null) 'submitted_at': submittedAt!.toIso8601String(),
      if (verifiedAt != null) 'verified_at': verifiedAt!.toIso8601String(),
      if (sanctionedAt != null) 'sanctioned_at': sanctionedAt!.toIso8601String(),
      if (disbursedAt != null) 'disbursed_at': disbursedAt!.toIso8601String(),
    };
  }
}
