// lib/features/family/repositories/family_repository.dart
import 'package:sih_app/models/family_member.dart';

class FamilyRepository {
  Future<List<FamilyMemberModel>> getFamilyMembers({String? familyId}) async {
    // Returns family members
    return const [
      FamilyMemberModel(
        id: '1',
        name: 'Ramesh Gavit',
        relation: 'Self',
        education: 'Diploma 2nd Year',
        scholarshipStatus: 'Active Application',
        apaarId: 'AP-8849-2024',
      ),
      FamilyMemberModel(
        id: '2',
        name: 'Sunita Gavit',
        relation: 'Sister',
        education: 'Class 10',
        scholarshipStatus: 'Pre-Matric Eligible',
        apaarId: 'AP-9921-2024',
      ),
    ];
  }
}
