// lib/features/scholarships/repositories/scholarship_repository.dart
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/scholarship.dart';

class ScholarshipRepository {
  /// Fetch all active scholarship schemes from Supabase
  Future<List<SchemeModel>> getSchemes() async {
    final schemes = await SupabaseService.fetchSchemes();
    if (schemes.isNotEmpty) {
      return schemes;
    }

    // Default fallback schemes
    return const [
      SchemeModel(
        code: 'PMS_ST',
        name: 'Post-Matric Scholarship for ST Students',
        maxIncomeLimit: 250000,
        estimatedBenefitMin: 15000,
        estimatedBenefitMax: 25000,
        legacySource: 'NSP',
      ),
      SchemeModel(
        code: 'PRE_MATRIC',
        name: 'Pre-Matric Scholarship for ST Students',
        maxIncomeLimit: 250000,
        estimatedBenefitMin: 3500,
        estimatedBenefitMax: 7000,
        legacySource: 'NSP',
      ),
      SchemeModel(
        code: 'TOP_CLASS',
        name: 'Top Class Education Scheme for ST Students',
        maxIncomeLimit: 600000,
        estimatedBenefitMin: 25000,
        estimatedBenefitMax: 100000,
        legacySource: 'NSP',
      ),
      SchemeModel(
        code: 'NFST',
        name: 'National Fellowship for Higher Education of ST Students',
        maxIncomeLimit: null,
        estimatedBenefitMin: 31000,
        estimatedBenefitMax: 35000,
        legacySource: 'SFMP_CANARA',
      ),
      SchemeModel(
        code: 'NOS',
        name: 'National Overseas Scholarship for ST Students',
        maxIncomeLimit: 800000,
        estimatedBenefitMin: 500000,
        estimatedBenefitMax: 2500000,
        legacySource: 'NOS_STANDALONE',
      ),
    ];
  }

  /// Get scheme by code
  Future<SchemeModel?> getSchemeByCode(String code) async {
    return SupabaseService.fetchSchemeByCode(code);
  }
}
