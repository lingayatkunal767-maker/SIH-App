// jago_repository.dart
// Provides student data, application state, and chat logging to the JAGO assistant.
// Integrated with MoTA Supabase Cloud database with seamless local fallback.

import 'dart:developer' as developer;
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/app/config/supabase_config.dart';

class JagoRepository {
  /// Fetch current student profile from Supabase (respects logged-in student)
  Future<Map<String, dynamic>> getStudentProfile() async {
    try {
      final student = await SupabaseService.fetchStudent();
      if (student != null) {
        return {
          'id': student.id,
          'name': student.fullName,
          'category': 'Scheduled Tribe (${student.tribeCommunity})',
          'district': student.district ?? student.domicileState,
          'institution': student.currentClassOrDegree,
          'course': student.currentClassOrDegree,
          'familyIncome': student.annualIncome != null
              ? '₹${student.annualIncome!.toInt()} / year'
              : '₹1,50,000 / year',
          'apaarId': student.apaarId,
        };
      }
    } catch (e) {
      developer.log('Error fetching student profile for JAGO: $e', name: 'JagoRepository');
    }

    // Default fallback profile (Rahul Gavit)
    return {
      'id': 'dddddddd-dddd-dddd-dddd-dddddddddddd',
      'name': 'Rahul Gavit',
      'category': 'Scheduled Tribe (Bhil/Gavit)',
      'district': 'Nandurbar, Maharashtra',
      'institution': 'Government Tribal Higher Secondary School',
      'course': 'Class 12 (Higher Secondary)',
      'familyIncome': '₹1,50,000 / year',
      'apaarId': 'AP-9921-2024',
    };
  }

  /// Active application status from Supabase (filtered by current student)
  Future<Map<String, dynamic>> getActiveApplication() async {
    if (SupabaseService.isInitialized) {
      try {
        final client = SupabaseService.client;
        final student = await SupabaseService.fetchStudent();
        final studentId = student?.id;

        var query = client.from(SupabaseConfig.tableApplications).select();
        if (studentId != null && studentId.isNotEmpty) {
          query = query.eq('student_id', studentId);
        }
        final app = await query
            .order('submitted_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (app != null) {
          final appId = app['id'] as String;
          // Check for active deficiencies sorted by latest first
          final defs = await client
              .from(SupabaseConfig.tableDeficiencies)
              .select()
              .eq('application_id', appId)
              .eq('status', 'Pending')
              .order('created_at', ascending: false);

          final hasDeficiency = defs.isNotEmpty;
          final latestDef = hasDeficiency ? defs.first : null;
          final docType = latestDef != null
              ? latestDef['document_type'] as String? ?? 'Document'
              : (app['flagged_exception'] as String? ?? 'Document');
          final deficiencyReason = latestDef != null
              ? latestDef['rejection_reason'] as String? ?? 'Action needed on uploaded document'
              : (app['flagged_exception'] != null ? 'Clarification requested: ${app['flagged_exception']}' : null);
          final deficiencyAction = latestDef != null
              ? latestDef['action_required_en'] as String? ?? 'Please re-upload valid document'
              : 'Please upload valid certificate via DigiVault to resolve exception.';

          // Check for disbursements
          final disb = await client
              .from(SupabaseConfig.tableDisbursements)
              .select()
              .eq('application_id', appId)
              .order('settled_at', ascending: false)
              .limit(1)
              .maybeSingle();

          final schemeCode = app['scheme_code'] as String? ?? 'PMS_ST';
          String schemeName = app['course_name'] ?? 'Post-Matric Scholarship for ST Students';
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
          final isApproved = statusStr == 'APPROVED';
          final isCompletedOrCleared = isSanctioned || isDisbursed || isApproved;
          final effectiveDeficiency = hasDeficiency && !isCompletedOrCleared;

          return {
            'applicationId': appId,
            'schemeCode': schemeCode,
            'schemeName': schemeName,
            'academicYear': app['academic_year'] ?? 'AY 2024–25',
            'status': statusStr,
            'currentStage': app['current_stage'] ?? (isDisbursed ? 7 : isSanctioned ? 5 : 3),
            'healthScore': isCompletedOrCleared ? 100 : (app['health_score'] ?? 90),
            'verifyingOfficer': 'District Tribal Welfare Officer (DTWO)',
            'stCertificateStatus': 'Verified via DigiVault',
            'incomeCertificateStatus': effectiveDeficiency
                ? 'Action needed — Renewal required'
                : 'Verified via DigiVault',
            'incomeDeficiency': effectiveDeficiency,
            'deficiencyDocType': docType,
            'deficiencyReason': deficiencyReason,
            'deficiencyAction': deficiencyAction,
            'dbtStatus': 'Aadhaar Seeded & Active on NPCI',
            'bankName': disb != null
                ? '${disb['bank_name']} (A/C ${disb['account_masked']})'
                : (app['bank_name'] != null ? '${app['bank_name']} (${app['account_number_masked'] ?? ''})' : 'State Bank of India (A/C ending in 9921)'),
            'disbursementAmount': app['sanctioned_amount'] != null
                ? '₹${(app['sanctioned_amount'] as num).toInt()} (Sanctioned)'
                : '₹20,000 (Tuition + Maintenance)',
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

  /// Query the Supabase jago_knowledge table using simple keyword matching
  Future<String?> queryJagoKnowledge(String query, String langCode) async {
    if (!SupabaseService.isInitialized) return null;
    try {
      final client = SupabaseService.client;
      final lang = langCode.toUpperCase();
      
      // Basic keyword extraction
      final words = query.toLowerCase().split(' ').where((w) => w.length > 3).toList();
      if (words.isEmpty) return null;

      // Search by title first
      var res = await client.from('jago_knowledge')
          .select('content')
          .eq('language', lang)
          .eq('is_active', true)
          .ilike('title', '%${words.first}%')
          .limit(1)
          .maybeSingle();
          
      if (res != null && res['content'] != null) {
        return res['content'] as String;
      }

      // Fallback to content search
      res = await client.from('jago_knowledge')
          .select('content')
          .eq('language', lang)
          .eq('is_active', true)
          .ilike('content', '%${words.first}%')
          .limit(1)
          .maybeSingle();

      if (res != null && res['content'] != null) {
        return res['content'] as String;
      }
    } catch (e) {
      developer.log('Error querying jago_knowledge: $e', name: 'JagoRepository');
    }
    return null;
  }
}
