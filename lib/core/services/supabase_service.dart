// lib/core/services/supabase_service.dart
import 'dart:developer' as developer;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sih_app/app/config/supabase_config.dart';
import 'package:sih_app/models/scholarship.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/document.dart';
import 'package:sih_app/models/deficiency.dart';
import 'package:sih_app/models/payment.dart';
import 'package:sih_app/models/institute.dart';

/// Central Supabase service providing access to the shared MoTA database,
/// authentication, storage, and real-time streams.
class SupabaseService {
  static bool _initialized = false;

  /// True if Supabase client has been successfully initialized
  static bool get isInitialized => _initialized;

  /// Direct client instance
  static SupabaseClient get client => Supabase.instance.client;

  /// Initialize Supabase with Cloud configuration
  static Future<void> init() async {
    if (_initialized) return;
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        // ignore: deprecated_member_use
        anonKey: SupabaseConfig.supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _initialized = true;
      developer.log('Supabase initialized successfully: ${SupabaseConfig.supabaseUrl}', name: 'SupabaseService');
    } catch (e, st) {
      developer.log('Failed to initialize Supabase: $e', error: e, stackTrace: st, name: 'SupabaseService');
    }
  }

  // ===========================================================================
  // 1. SCHEMES
  // ===========================================================================

  /// Fetch all active scholarship schemes
  static Future<List<SchemeModel>> fetchSchemes() async {
    if (!_initialized) return [];
    try {
      final res = await client
          .from(SupabaseConfig.tableSchemes)
          .select()
          .eq('is_active', true)
          .order('name');
      return (res as List).map((row) => SchemeModel.fromJson(row)).toList();
    } catch (e) {
      developer.log('Error fetching schemes: $e', name: 'SupabaseService');
      return [];
    }
  }

  /// Fetch single scheme by scheme code (e.g., 'PMS_ST', 'TOP_CLASS')
  static Future<SchemeModel?> fetchSchemeByCode(String code) async {
    if (!_initialized) return null;
    try {
      final res = await client
          .from(SupabaseConfig.tableSchemes)
          .select()
          .eq('code', code)
          .maybeSingle();
      if (res == null) return null;
      return SchemeModel.fromJson(res);
    } catch (e) {
      developer.log('Error fetching scheme $code: $e', name: 'SupabaseService');
      return null;
    }
  }

  // ===========================================================================
  // 2. INSTITUTES
  // ===========================================================================

  /// Fetch verified institutes
  static Future<List<InstituteModel>> fetchInstitutes() async {
    if (!_initialized) return [];
    try {
      final res = await client
          .from(SupabaseConfig.tableInstitutes)
          .select()
          .order('name');
      return (res as List).map((row) => InstituteModel.fromJson(row)).toList();
    } catch (e) {
      developer.log('Error fetching institutes: $e', name: 'SupabaseService');
      return [];
    }
  }

  // ===========================================================================
  // 3. STUDENTS
  // ===========================================================================

  /// Fetch student by internal UUID or auth ID
  static Future<StudentModel?> fetchStudent(String id) async {
    if (!_initialized) return null;
    try {
      final res = await client
          .from(SupabaseConfig.tableStudents)
          .select()
          .eq('id', id)
          .maybeSingle();
      if (res == null) return null;
      return StudentModel.fromJson(res);
    } catch (e) {
      developer.log('Error fetching student $id: $e', name: 'SupabaseService');
      return null;
    }
  }

  /// Fetch student by APAAR ID (e.g., 'AP-8849-2024')
  static Future<StudentModel?> fetchStudentByApaar(String apaarId) async {
    if (!_initialized) return null;
    try {
      final res = await client
          .from(SupabaseConfig.tableStudents)
          .select()
          .eq('apaar_id', apaarId)
          .maybeSingle();
      if (res == null) return null;
      return StudentModel.fromJson(res);
    } catch (e) {
      developer.log('Error fetching student by apaar $apaarId: $e', name: 'SupabaseService');
      return null;
    }
  }

  /// Create or update student profile
  static Future<bool> upsertStudent(StudentModel student) async {
    if (!_initialized) return false;
    try {
      await client
          .from(SupabaseConfig.tableStudents)
          .upsert(student.toJson(), onConflict: 'apaar_id');
      return true;
    } catch (e) {
      developer.log('Error upserting student: $e', name: 'SupabaseService');
      return false;
    }
  }

  // ===========================================================================
  // 4. APPLICATIONS
  // ===========================================================================

  /// Fetch applications for a student (or all if studentId is omitted)
  static Future<List<ApplicationModel>> fetchApplications({String? studentId}) async {
    if (!_initialized) return [];
    try {
      var query = client.from(SupabaseConfig.tableApplications).select();
      if (studentId != null && studentId.isNotEmpty) {
        query = query.eq('student_id', studentId);
      }
      final res = await query.order('submitted_at', ascending: false);
      return (res as List).map((row) => ApplicationModel.fromJson(row)).toList();
    } catch (e) {
      developer.log('Error fetching applications: $e', name: 'SupabaseService');
      return [];
    }
  }

  /// Fetch application by ID
  static Future<ApplicationModel?> fetchApplicationById(String id) async {
    if (!_initialized) return null;
    try {
      final res = await client
          .from(SupabaseConfig.tableApplications)
          .select()
          .eq('id', id)
          .maybeSingle();
      if (res == null) return null;
      return ApplicationModel.fromJson(res);
    } catch (e) {
      developer.log('Error fetching application $id: $e', name: 'SupabaseService');
      return null;
    }
  }

  /// Submit or draft a new application
  static Future<bool> createApplication(ApplicationModel app) async {
    if (!_initialized) return false;
    try {
      await client
          .from(SupabaseConfig.tableApplications)
          .upsert(app.toJson(), onConflict: 'id');
      return true;
    } catch (e) {
      developer.log('Error creating application: $e', name: 'SupabaseService');
      return false;
    }
  }

  /// Real-time stream of applications for a student
  static Stream<List<ApplicationModel>> streamApplications(String studentId) {
    if (!_initialized) return const Stream.empty();
    return client
        .from(SupabaseConfig.tableApplications)
        .stream(primaryKey: ['id'])
        .eq('student_id', studentId)
        .map((list) => list.map((m) => ApplicationModel.fromJson(m)).toList());
  }

  // ===========================================================================
  // 5. DOCUMENTS & DIGIVAULT STORAGE
  // ===========================================================================

  /// Fetch student verified and uploaded documents
  static Future<List<StudentDocumentModel>> fetchStudentDocuments(String studentId) async {
    if (!_initialized) return [];
    try {
      final res = await client
          .from(SupabaseConfig.tableStudentDocuments)
          .select()
          .eq('student_id', studentId)
          .order('uploaded_at', ascending: false);
      return (res as List).map((row) => StudentDocumentModel.fromJson(row)).toList();
    } catch (e) {
      developer.log('Error fetching documents: $e', name: 'SupabaseService');
      return [];
    }
  }

  /// Save or record document metadata in Supabase
  static Future<bool> saveDocumentRecord(StudentDocumentModel doc) async {
    if (!_initialized) return false;
    try {
      await client
          .from(SupabaseConfig.tableStudentDocuments)
          .upsert(doc.toJson(), onConflict: 'id');
      return true;
    } catch (e) {
      developer.log('Error saving document record: $e', name: 'SupabaseService');
      return false;
    }
  }

  /// Upload file binary directly to Supabase Storage 'student-documents' bucket
  static Future<String?> uploadFileToVault({
    required String path,
    required List<int> fileBytes,
    required String mimeType,
  }) async {
    if (!_initialized) return null;
    try {
      final storage = client.storage.from(SupabaseConfig.documentsBucket);
      await storage.uploadBinary(
        path,
        fileBytes as dynamic,
        fileOptions: FileOptions(contentType: mimeType, upsert: true),
      );
      final publicUrl = storage.getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      developer.log('Error uploading file to vault: $e', name: 'SupabaseService');
      return null;
    }
  }

  // ===========================================================================
  // 6. DEFICIENCIES
  // ===========================================================================

  /// Fetch active deficiencies for an application
  static Future<List<DeficiencyModel>> fetchDeficiencies(String applicationId) async {
    if (!_initialized) return [];
    try {
      final res = await client
          .from(SupabaseConfig.tableDeficiencies)
          .select()
          .eq('application_id', applicationId)
          .order('created_at', ascending: false);
      return (res as List).map((row) => DeficiencyModel.fromJson(row)).toList();
    } catch (e) {
      developer.log('Error fetching deficiencies: $e', name: 'SupabaseService');
      return [];
    }
  }

  /// Mark deficiency as resubmitted or cleared
  static Future<bool> updateDeficiencyStatus(String deficiencyId, String status) async {
    if (!_initialized) return false;
    try {
      await client
          .from(SupabaseConfig.tableDeficiencies)
          .update({'status': status})
          .eq('id', deficiencyId);
      return true;
    } catch (e) {
      developer.log('Error updating deficiency status: $e', name: 'SupabaseService');
      return false;
    }
  }

  // ===========================================================================
  // 7. DISBURSEMENTS
  // ===========================================================================

  /// Fetch DBT disbursements for an application
  static Future<List<DisbursementModel>> fetchDisbursements(String applicationId) async {
    if (!_initialized) return [];
    try {
      final res = await client
          .from(SupabaseConfig.tableDisbursements)
          .select()
          .eq('application_id', applicationId);
      return (res as List).map((row) => DisbursementModel.fromJson(row)).toList();
    } catch (e) {
      developer.log('Error fetching disbursements: $e', name: 'SupabaseService');
      return [];
    }
  }
}
