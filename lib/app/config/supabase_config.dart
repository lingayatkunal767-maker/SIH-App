// lib/app/config/supabase_config.dart
// Configuration constants for the MoTA Scholarship Supabase Cloud backend.
// Shared with the Web Dashboard project.

class SupabaseConfig {
  /// Supabase Cloud Project URL
  static const String supabaseUrl = 'https://kvkptkctpiubbtoixxpm.supabase.co';

  /// Supabase Cloud Public Anonymous Key
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt2a3B0a2N0cGl1YmJ0b2l4eHBtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTA1MjQwMzYsImV4cCI6MjEwNjEwMDAzNn0.newqwahOjEYwENR1ikOiEnuCMnTkgvExdmfQ5e4jysM';

  /// Storage bucket for verified student documents & DigiVault
  static const String documentsBucket = 'student-documents';

  /// Database tables
  static const String tableSchemes = 'schemes';
  static const String tableInstitutes = 'institutes';
  static const String tableStudents = 'students';
  static const String tableApplications = 'applications';
  static const String tableStudentDocuments = 'student_documents';
  static const String tableDeficiencies = 'deficiencies';
  static const String tableDisbursements = 'disbursements';
  static const String tableCoverageGaps = 'coverage_gaps';
  static const String tableFamilies = 'families';
  static const String tableNotifications = 'student_notifications';
  static const String tableJagoChatHistory = 'jago_chat_history';
}
