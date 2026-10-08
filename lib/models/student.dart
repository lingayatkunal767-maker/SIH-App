// lib/models/student.dart
// Represents a student profile from the 'students' table.

class StudentModel {
  final String id;
  final String? familyId;
  final String apaarId;
  final String fullName;
  final String aadhaarMasked;
  final String tribeCommunity;
  final bool isPvtg;
  final String domicileState;
  final String currentClassOrDegree;
  final String? currentInstituteId;
  final bool hasNetJrf;
  final String disabilityStatus;
  final String phone;
  final DateTime? dob;
  final String? email;
  final String? district;
  final String? address;
  final double? annualIncome;
  final Map<String, dynamic>? academicDetails;
  final DateTime? createdAt;

  const StudentModel({
    required this.id,
    this.familyId,
    required this.apaarId,
    required this.fullName,
    required this.aadhaarMasked,
    required this.tribeCommunity,
    this.isPvtg = false,
    required this.domicileState,
    required this.currentClassOrDegree,
    this.currentInstituteId,
    this.hasNetJrf = false,
    this.disabilityStatus = 'None',
    required this.phone,
    this.dob,
    this.email,
    this.district,
    this.address,
    this.annualIncome,
    this.academicDetails,
    this.createdAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as String? ?? '',
      familyId: json['family_id'] as String?,
      apaarId: json['apaar_id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      aadhaarMasked: json['aadhaar_masked'] as String? ?? '',
      tribeCommunity: json['tribe_community'] as String? ?? '',
      isPvtg: json['is_pvtg'] as bool? ?? false,
      domicileState: json['domicile_state'] as String? ?? '',
      currentClassOrDegree: json['current_class_or_degree'] as String? ?? '',
      currentInstituteId: json['current_institute_id'] as String?,
      hasNetJrf: json['has_net_jrf'] as bool? ?? false,
      disabilityStatus: json['disability_status'] as String? ?? 'None',
      phone: json['phone'] as String? ?? '',
      dob: json['dob'] != null
          ? DateTime.tryParse(json['dob'].toString())
          : null,
      email: json['email'] as String?,
      district: json['district'] as String?,
      address: json['address'] as String?,
      annualIncome: (json['annual_income'] as num?)?.toDouble(),
      academicDetails: json['academic_details'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'family_id': familyId,
      'apaar_id': apaarId,
      'full_name': fullName,
      'aadhaar_masked': aadhaarMasked,
      'tribe_community': tribeCommunity,
      'is_pvtg': isPvtg,
      'domicile_state': domicileState,
      'current_class_or_degree': currentClassOrDegree,
      'current_institute_id': currentInstituteId,
      'has_net_jrf': hasNetJrf,
      'disability_status': disabilityStatus,
      'phone': phone,
      if (dob != null) 'dob': dob!.toIso8601String(),
      if (email != null) 'email': email,
      if (district != null) 'district': district,
      if (address != null) 'address': address,
      if (annualIncome != null) 'annual_income': annualIncome,
    };
  }

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'ST';
  }

  String get state => domicileState;
  String get casteTribe => tribeCommunity;
  String get gender => 'Female';
  String get collegeName => currentInstituteId ?? 'Government Higher Secondary School';
}
