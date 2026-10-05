// lib/models/family_member.dart

class FamilyMemberModel {
  final String id;
  final String name;
  final String relation;
  final String education;
  final String? scholarshipStatus;
  final String? apaarId;

  const FamilyMemberModel({
    required this.id,
    required this.name,
    required this.relation,
    required this.education,
    this.scholarshipStatus,
    this.apaarId,
  });

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) {
    return FamilyMemberModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      relation: json['relation'] as String? ?? '',
      education: json['education'] as String? ?? '',
      scholarshipStatus: json['scholarship_status'] as String?,
      apaarId: json['apaar_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'relation': relation,
      'education': education,
      if (scholarshipStatus != null) 'scholarship_status': scholarshipStatus,
      if (apaarId != null) 'apaar_id': apaarId,
    };
  }
}
