// lib/models/verification.dart

class VerificationItemModel {
  final String id;
  final String title;
  final String documentType;
  final String status; // 'Verified', 'Pending', 'Rejected', 'Exception'
  final String source; // 'DigiLocker', 'Manual Upload', 'College Nodal'
  final DateTime? verifiedAt;
  final String? rejectionReason;

  const VerificationItemModel({
    required this.id,
    required this.title,
    required this.documentType,
    required this.status,
    required this.source,
    this.verifiedAt,
    this.rejectionReason,
  });

  factory VerificationItemModel.fromJson(Map<String, dynamic> json) {
    return VerificationItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      documentType: json['document_type'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending',
      source: json['source'] as String? ?? 'Manual Upload',
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'] as String)
          : null,
      rejectionReason: json['rejection_reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'document_type': documentType,
      'status': status,
      'source': source,
      if (verifiedAt != null) 'verified_at': verifiedAt!.toIso8601String(),
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
    };
  }
}
