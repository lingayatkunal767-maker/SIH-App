// lib/features/payments/repositories/payment_repository.dart
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/payment.dart';

class PaymentRepository {
  /// Fetch all disbursements associated with an application
  Future<List<DisbursementModel>> getDisbursements(String applicationId) async {
    return SupabaseService.fetchDisbursements(applicationId);
  }
}
