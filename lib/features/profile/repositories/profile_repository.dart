// lib/features/profile/repositories/profile_repository.dart
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/student.dart';

class ProfileRepository {
  /// Fetch student profile by ID or APAAR ID
  Future<StudentModel?> getStudentProfile({String? apaarId, String? studentId}) async {
    if (apaarId != null && apaarId.isNotEmpty) {
      final student = await SupabaseService.fetchStudentByApaar(apaarId);
      if (student != null) return student;
    }

    if (studentId != null && studentId.isNotEmpty) {
      final student = await SupabaseService.fetchStudent(studentId);
      if (student != null) return student;
    }

    // Default student profile
    return const StudentModel(
      id: 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
      apaarId: 'AP-8849-2024',
      fullName: 'Rahul Gavit',
      aadhaarMasked: '•••• •••• 8849',
      tribeCommunity: 'Bhil Tribe',
      domicileState: 'Maharashtra',
      currentClassOrDegree: 'Diploma in Computer Engineering (2nd Year)',
      phone: '+91 98765-43210',
    );
  }

  /// Update or create student profile in Supabase
  Future<bool> updateProfile(StudentModel student) async {
    return SupabaseService.upsertStudent(student);
  }
}
