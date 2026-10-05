// lib/models/document.dart
// Represents a student document record from the 'student_documents' table.

class StudentDocumentModel {
  final String id;
  final String studentId;
  final String? applicationId;
  final String category;
  final String documentName;
  final String bucketId;
  final String filePath;
  final int? fileSizeBytes;
  final String mimeType;
  final bool isDigilockerVerified;
  final String? digilockerUri;
  final String verificationStatus; // 'Pending' | 'Verified' | 'Rejected' | 'Exception'
  final String? rejectionReason;
  final bool isReusable;
  final String? issuedDate;
  final String? expiryDate;
  final DateTime? uploadedAt;
  final DateTime? verifiedAt;
  final String? verifiedByOfficerId;

  const StudentDocumentModel({
    required this.id,
    required this.studentId,
    this.applicationId,
    required this.category,
    required this.documentName,
    this.bucketId = 'student-documents',
    required this.filePath,
    this.fileSizeBytes,
    this.mimeType = 'application/pdf',
    this.isDigilockerVerified = false,
    this.digilockerUri,
    this.verificationStatus = 'Pending',
    this.rejectionReason,
    this.isReusable = true,
    this.issuedDate,
    this.expiryDate,
    this.uploadedAt,
    this.verifiedAt,
    this.verifiedByOfficerId,
  });

  factory StudentDocumentModel.fromJson(Map<String, dynamic> json) {
    return StudentDocumentModel(
      id: json['id'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      applicationId: json['application_id'] as String?,
      category: json['category'] as String? ?? 'GENERAL',
      documentName: json['document_name'] as String? ?? '',
      bucketId: json['bucket_id'] as String? ?? 'student-documents',
      filePath: json['file_path'] as String? ?? '',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt(),
      mimeType: json['mime_type'] as String? ?? 'application/pdf',
      isDigilockerVerified: json['is_digilocker_verified'] as bool? ?? false,
      digilockerUri: json['digilocker_uri'] as String?,
      verificationStatus: json['verification_status'] as String? ?? 'Pending',
      rejectionReason: json['rejection_reason'] as String?,
      isReusable: json['is_reusable'] as bool? ?? true,
      issuedDate: json['issued_date'] as String?,
      expiryDate: json['expiry_date'] as String?,
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.tryParse(json['uploaded_at'] as String)
          : null,
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'] as String)
          : null,
      verifiedByOfficerId: json['verified_by_officer_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      if (applicationId != null) 'application_id': applicationId,
      'category': category,
      'document_name': documentName,
      'bucket_id': bucketId,
      'file_path': filePath,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      'mime_type': mimeType,
      'is_digilocker_verified': isDigilockerVerified,
      if (digilockerUri != null) 'digilocker_uri': digilockerUri,
      'verification_status': verificationStatus,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      'is_reusable': isReusable,
      if (issuedDate != null) 'issued_date': issuedDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (uploadedAt != null) 'uploaded_at': uploadedAt!.toIso8601String(),
      if (verifiedAt != null) 'verified_at': verifiedAt!.toIso8601String(),
      if (verifiedByOfficerId != null) 'verified_by_officer_id': verifiedByOfficerId,
    };
  }
}
