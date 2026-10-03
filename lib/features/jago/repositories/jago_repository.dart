// jago_repository.dart
// Provides student data and application state to the JAGO assistant.
// Once your database is created tonight, simply plug in Supabase queries here!

class JagoRepository {
  // Mock current student profile (can be swapped with Supabase query tonight)
  Future<Map<String, dynamic>> getStudentProfile() async {
    // Example future Supabase query:
    // final user = Supabase.instance.client.auth.currentUser;
    // final res = await Supabase.instance.client.from('students').select().eq('id', user.id).single();
    // return res;

    await Future.delayed(const Duration(milliseconds: 100)); // simulate quick local fetch
    return {
      'name': 'Ramesh Gavit',
      'category': 'Scheduled Tribe (ST - Bhil)',
      'district': 'Nashik, Maharashtra',
      'institution': 'Government Polytechnic College',
      'course': 'Diploma in Computer Engineering (2nd Year)',
      'familyIncome': '₹1,80,000 / year',
    };
  }

  // Active application status
  Future<Map<String, dynamic>> getActiveApplication() async {
    // Example future Supabase query:
    // final res = await Supabase.instance.client.from('applications').select().eq('status', 'active').maybeSingle();
    // return res;

    await Future.delayed(const Duration(milliseconds: 100));
    return {
      'applicationId': 'MOTA-ST-2024-88419',
      'schemeName': 'Post-Matric Scholarship for ST Students',
      'academicYear': 'AY 2024–25',
      'status': 'UNDER VERIFICATION',
      'verifyingOfficer': 'District Tribal Welfare Officer (DTWO), Nashik',
      'stCertificateStatus': 'Verified via DigiVault',
      'incomeCertificateStatus': 'Action needed — Update for FY 24-25',
      'incomeDeficiency': true,
      'dbtStatus': 'Aadhaar Seeded & Active on NPCI',
      'bankName': 'State Bank of India (A/C ending in 4102)',
      'disbursementAmount': '₹18,500 (Tuition + Maintenance Allowance)',
    };
  }

  // List of major MoTA schemes for tribal students
  List<Map<String, String>> getAvailableSchemes() {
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
