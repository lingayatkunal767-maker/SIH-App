// lib/models/institute.dart
// Represents an institute from the 'institutes' table.

class InstituteModel {
  final String id;
  final String name;
  final String aisheCode;
  final bool isTopClassEligible;
  final String? nodalOfficerName;
  final String? nodalOfficerRole;
  final String? nodalOfficerPhone;
  final String? nodalOfficerEmail;
  final String district;
  final String state;

  const InstituteModel({
    required this.id,
    required this.name,
    required this.aisheCode,
    this.isTopClassEligible = false,
    this.nodalOfficerName,
    this.nodalOfficerRole,
    this.nodalOfficerPhone,
    this.nodalOfficerEmail,
    required this.district,
    required this.state,
  });

  factory InstituteModel.fromJson(Map<String, dynamic> json) {
    return InstituteModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      aisheCode: json['aishe_code'] as String? ?? '',
      isTopClassEligible: json['is_top_class_eligible'] as bool? ?? false,
      nodalOfficerName: json['nodal_officer_name'] as String?,
      nodalOfficerRole: json['nodal_officer_role'] as String?,
      nodalOfficerPhone: json['nodal_officer_phone'] as String?,
      nodalOfficerEmail: json['nodal_officer_email'] as String?,
      district: json['district'] as String? ?? '',
      state: json['state'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'aishe_code': aisheCode,
      'is_top_class_eligible': isTopClassEligible,
      if (nodalOfficerName != null) 'nodal_officer_name': nodalOfficerName,
      if (nodalOfficerRole != null) 'nodal_officer_role': nodalOfficerRole,
      if (nodalOfficerPhone != null) 'nodal_officer_phone': nodalOfficerPhone,
      if (nodalOfficerEmail != null) 'nodal_officer_email': nodalOfficerEmail,
      'district': district,
      'state': state,
    };
  }
}
