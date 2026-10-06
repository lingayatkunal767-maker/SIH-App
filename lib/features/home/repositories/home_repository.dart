// lib/features/home/repositories/home_repository.dart
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/deficiency.dart';
import 'package:sih_app/models/payment.dart';

class HomeRepository {
  /// Fetch student active application
  Future<ApplicationModel?> getActiveApplication({String? studentId}) async {
    final apps = await SupabaseService.fetchApplications(studentId: studentId);
    if (apps.isNotEmpty) {
      return apps.first;
    }
    return null;
  }

  /// Fetch deficiencies for current application
  Future<List<DeficiencyModel>> getDeficiencies(String applicationId) async {
    return SupabaseService.fetchDeficiencies(applicationId);
  }

  /// Fetch disbursements for current application
  Future<List<DisbursementModel>> getDisbursements(String applicationId) async {
    return SupabaseService.fetchDisbursements(applicationId);
  }
}
