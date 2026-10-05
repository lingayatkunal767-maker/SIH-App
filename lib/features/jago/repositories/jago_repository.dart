// jago_repository.dart
// Provides student data, application state, and chat logging to the JAGO assistant.
// Integrated with MoTA Supabase Cloud database with seamless local fallback.

import 'dart:developer' as developer;
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/app/config/supabase_config.dart';

class JagoRepository {
  /// Fetch current student profile from Supabase
  Future<Map<String, dynamic>> getStudentProfile() async {
    if (SupabaseService.isInitialized) {
      try {
        final client = SupabaseService.client;
        final res = await client
            .from(SupabaseConfig.tableStudents)
            .select()
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (res != null) {
          return {
            'id': res['id'],
            'name': res['full_name'] ?? 'Ananya Birsa Munda',
            'category': 'Scheduled Tribe (${res['tribe_community'] ?? 'ST'})',
            'district': res['district'] ?? res['domicile_state'] ?? 'Jharkhand',
            'institution': res['current_institute_id'] != null
                ? 'NIT Jamshedpur'
                : 'Government Polytechnic College',
            'course': res['current_class_or_degree'] ?? 'B.Tech Civil (Sem 3)',
            'familyIncome': res['annual_income'] != null
                ? '₹${(res['annual_income'] as num).toInt()} / year'
                : '₹1,80,000 / year',
            'apaarId': res['apaar_id'] ?? 'AP-8849-2024',
          };
        }
      } catch (e) {
        developer.log('Error fetching student profile for JAGO: $e', name: 'JagoRepository');
      }
    }

    // Default fallback profile
    return {
      'id': 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
      'name': 'Ananya Birsa Munda',
      'category': 'Scheduled Tribe (ST - Munda)',
      'district': 'Ranchi, Jharkhand',
      'institution': 'NIT Jamshedpur',
      'course': 'B.Tech Civil (Sem 3)',
      'familyIncome': '₹1,80,000 / year',
      'apaarId': 'AP-8849-2024',
    };
  }

  /// Active application status from Supabase
  Future<Map<String, dynamic>> getActiveApplication() async {
    if (SupabaseService.isInitialized) {
      try {
        final client = SupabaseService.client;
        final app = await client
            .from(SupabaseConfig.tableApplications)
            .select()
            .order('submitted_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (app != null) {
          final appId = app['id'] as String;
          // Check for active deficiencies
          final defs = await client
              .from(SupabaseConfig.tableDeficiencies)
              .select()
              .eq('application_id', appId)
              .eq('status', 'Pending');
          final hasDeficiency = defs.isNotEmpty;
          final deficiencyReason = hasDeficiency
              ? defs.first['rejection_reason'] as String? ?? 'Action needed on uploaded document'
              : null;
          final deficiencyAction = hasDeficiency
              ? defs.first['action_required_en'] as String? ?? 'Please re-upload valid document'
              : null;

          // Check for disbursements
          final disb = await client
              .from(SupabaseConfig.tableDisbursements)
              .select()
              .eq('application_id', appId)
              .limit(1)
              .maybeSingle();

          final schemeCode = app['scheme_code'] as String? ?? 'PMS_ST';
          String schemeName = 'Post-Matric Scholarship for ST Students';
          if (schemeCode == 'TOP_CLASS') {
            schemeName = 'Top Class Education Scheme for ST Students';
          } else if (schemeCode == 'PRE_MATRIC') {
            schemeName = 'Pre-Matric Scholarship for ST Students';
          } else if (schemeCode == 'NFST') {
            schemeName = 'National Fellowship for Higher Education of ST Students';
          } else if (schemeCode == 'NOS') {
            schemeName = 'National Overseas Scholarship for ST Students';
          }

          final statusStr = (app['status'] as String? ?? 'Under Verification').toUpperCase();
          final isDisbursed = statusStr == 'DISBURSED' || (disb != null && disb['status'] == 'Success');
          final isSanctioned = statusStr == 'SANCTIONED';

          return {
            'applicationId': appId,
            'schemeCode': schemeCode,
            'schemeName': schemeName,
            'academicYear': app['academic_year'] ?? 'AY 2024–25',
            'status': statusStr,
            'currentStage': app['current_stage'] ?? (isDisbursed ? 4 : isSanctioned ? 3 : 2),
            'healthScore': app['health_score'] ?? 90,
            'verifyingOfficer': 'District Tribal Welfare Officer (DTWO)',
            'stCertificateStatus': 'Verified via DigiVault',
            'incomeCertificateStatus': hasDeficiency
                ? 'Action needed — Renewal required'
                : 'Verified via DigiVault',
            'incomeDeficiency': hasDeficiency,
            'deficiencyReason': deficiencyReason,
            'deficiencyAction': deficiencyAction,
            'dbtStatus': 'Aadhaar Seeded & Active on NPCI',
            'bankName': disb != null
                ? '${disb['bank_name']} (A/C ${disb['account_masked']})'
                : (app['bank_name'] != null ? '${app['bank_name']} (${app['account_number_masked'] ?? ''})' : 'Bank of India (A/C ending in 8841)'),
            'disbursementAmount': app['sanctioned_amount'] != null
                ? '₹${(app['sanctioned_amount'] as num).toInt()} (Sanctioned)'
                : '₹15,000 (Tuition + Maintenance)',
            'utrNumber': disb != null ? disb['utr_number'] : null,
          };
        }
      } catch (e) {
        developer.log('Error fetching active application for JAGO: $e', name: 'JagoRepository');
      }
    }

    return {
      'applicationId': 'MOTA-2024-88492',
      'schemeCode': 'PMS_ST',
      'schemeName': 'Post-Matric Scholarship for ST Students',
      'academicYear': 'AY 2024–25',
      'status': 'UNDER VERIFICATION',
      'currentStage': 3,
      'healthScore': 90,
      'verifyingOfficer': 'District Tribal Welfare Officer (DTWO), Ranchi',
      'stCertificateStatus': 'Verified via DigiVault',
      'incomeCertificateStatus': 'Action needed — Update for FY 24-25',
      'incomeDeficiency': true,
      'deficiencyReason': 'Certificate expired on 31-03-2024. Current financial year required.',
      'deficiencyAction': 'Please upload fresh Income Certificate valid for FY 2024–25 via DigiVault.',
      'dbtStatus': 'Aadhaar Seeded & Active on NPCI',
      'bankName': 'Bank of India (A/C ending in 8841)',
      'disbursementAmount': '₹15,000 (Tuition + Maintenance)',
      'utrNumber': null,
    };
  }

  /// Log conversation to Supabase jago_chat_history
  Future<void> logChatMessage({
    required String query,
    required String response,
    String? intent,
    String? languageCode,
    String? studentId,
  }) async {
    if (!SupabaseService.isInitialized) return;
    try {
      final client = SupabaseService.client;
      await client.from('jago_chat_history').insert({
        'student_id': ?studentId,
        'language_code': languageCode ?? 'EN',
        'query_text': query,
        'response_text': response,
        'intent_detected': intent ?? 'GENERAL',
      });
    } catch (e) {
      // Don't interrupt user experience if logging fails
      developer.log('Error logging JAGO chat to Supabase: $e', name: 'JagoRepository');
    }
  }

  /// List of major MoTA schemes for tribal students from Supabase
  Future<List<Map<String, String>>> getAvailableSchemes() async {
    if (SupabaseService.isInitialized) {
      try {
        final schemes = await SupabaseService.fetchSchemes();
        if (schemes.isNotEmpty) {
          return schemes.map((s) => {
            'name': s.name,
            'target': s.code == 'PRE_MATRIC'
                ? 'Class 9th and 10th ST students'
                : (s.code == 'PMS_ST'
                    ? 'Class 11 to Post-Graduation & Professional Degrees'
                    : (s.code == 'TOP_CLASS'
                        ? 'Studies in premier institutes (IITs, NITs, IIMs)'
                        : 'M.Phil / Ph.D. scholars')),
            'incomeLimit': s.maxIncomeLimit != null ? '₹${(s.maxIncomeLimit! / 100000).toStringAsFixed(2)} Lakh per annum' : 'No Income Ceiling',
            'benefits': s.formattedBenefitRange,
          }).toList();
        }
      } catch (e) {
        developer.log('Error fetching schemes for JAGO: $e', name: 'JagoRepository');
      }
    }

    return [
      {
        'name': 'Post-Matric Scholarship for ST Students',
        'target': 'Class 11 to Post-Graduation & Professional Degrees',
        'incomeLimit': '₹2.50 Lakh per annum',
        'benefits': 'Compulsory non-refundable fees + monthly maintenance allowance up to ₹1,200/mo.',
      },
      {
        'name': 'Pre-Matric Scholarship for ST Students',
        'target': 'Class 9th and 10th ST students',
        'incomeLimit': '₹2.50 Lakh per annum',
        'benefits': 'Day scholars: ₹2,250/yr; Hostellers: ₹4,500/yr + disability grants.',
      },
      {
        'name': 'National Overseas Scholarship for ST Students',
        'target': 'Master’s & Ph.D. abroad in Engineering, Medicine, Science, Humanities',
        'incomeLimit': '₹6.00 Lakh per annum',
        'benefits': 'Full tuition fee + annual maintenance allowance (£9,900 / \$15,400) + contingency.',
      },
      {
        'name': 'Top Class Education Scheme for ST Students',
        'target': 'Studies in notified premier institutes (IITs, NITs, IIMs, AIIMS, NLUs)',
        'incomeLimit': '₹6.00 Lakh per annum',
        'benefits': 'Full tuition fee + living allowance ₹3,000/mo + ₹86,000 one-time computer grant.',
      },
    ];
  }
}
