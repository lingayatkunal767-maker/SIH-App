// lib/features/verification/repositories/verification_repository.dart
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/document.dart';

class VerificationRepository {
  /// Fetch student documents with verification statuses
  Future<List<StudentDocumentModel>> getStudentDocuments(String studentId) async {
    return SupabaseService.fetchStudentDocuments(studentId);
  }

  /// Record verified document into Supabase
  Future<bool> saveVerifiedDocument(StudentDocumentModel doc) async {
    return SupabaseService.saveDocumentRecord(doc);
  }
}
