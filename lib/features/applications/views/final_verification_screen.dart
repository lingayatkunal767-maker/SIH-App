import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/application_submitted_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sih_app/core/services/supabase_service.dart';

class FinalVerificationScreen extends StatefulWidget {
  const FinalVerificationScreen({super.key});

  @override
  State<FinalVerificationScreen> createState() => _FinalVerificationScreenState();
}

class _FinalVerificationScreenState extends State<FinalVerificationScreen> {
  bool _isConfirmed = false;
  bool _isSubmitting = false;

  Future<void> _submitApplicationToSupabase() async {
    setState(() => _isSubmitting = true);
    try {
      final student = SupabaseService.currentStudent;
      if (student == null) throw Exception('Not logged in');

      await Supabase.instance.client.from('applications').insert({
        'student_id': student.id,
        'scheme_code': 'PMS_ST',
        'status': 'Submitted',
        'current_stage': 1,
        'health_score': 100,
        'legacy_source': 'App',
        'course_name': 'Post-Matric Scholarship for ST Students',
        'academic_year': '2024-25',
        'year_of_study': '1st Year',
        'submitted_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error submitting application: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
      rethrow;
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF4B2127);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, color: Color(0xFF36151C)),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        l10n?.appliedScholarshipsTitle ?? 'Applied Scholarships',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF36151C),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFE6DD),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.account_balance, color: Color(0xFF4B2127), size: 20),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      // Title block
                      Text(
                        l10n?.finalVerification ?? 'FINAL VERIFICATION',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF795548),
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                        style: const TextStyle(
                          fontSize: 26,
                          fontFamily: 'Times New Roman', // Or any serif font
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF36151C),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n?.motaAy2425 ?? 'Ministry of Tribal Affairs • AY 2024–25',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4B2127),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Card Header
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFF5F6),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(Icons.verified, color: primaryBrown, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            l10n?.applicationReadiness ?? 'Application Readiness',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF36151C),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3E8DF),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      l10n?.fourOfFourCompleted ?? '4 of 4 Completed',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF4B2127),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            // Rows
                            _buildReadinessRow(
                              icon: Icons.person_outline,
                              title: l10n?.personalInformation ?? 'Personal Information',
                              subtitle: l10n?.rahulGavitStCategory ?? 'Rahul Gavit • ST Category',
                              l10n: l10n,
                            ),
                            _buildDivider(),
                            _buildReadinessRow(
                              icon: Icons.school_outlined,
                              title: l10n?.educationAndInstitution ?? 'Education & Institution',
                              subtitle: l10n?.govtTribalSchool ?? 'Govt. Tribal Higher Secondary',
                              l10n: l10n,
                            ),
                            _buildDivider(),
                            _buildReadinessRow(
                              icon: Icons.folder_open_outlined,
                              title: l10n?.documentsLabel ?? 'Documents',
                              subtitle: l10n?.fourRequiredDocs ?? '4 required documents',
                              l10n: l10n,
                            ),
                            _buildDivider(),
                            _buildReadinessRow(
                              icon: Icons.account_balance_outlined,
                              title: l10n?.bankDbt ?? 'Bank / DBT',
                              subtitle: l10n?.aadhaarSeeded ?? 'Aadhaar seeded',
                              l10n: l10n,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Checkbox
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _isConfirmed,
                              onChanged: (val) {
                                setState(() {
                                  _isConfirmed = val ?? false;
                                });
                              },
                              activeColor: primaryBrown,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              side: const BorderSide(color: Color(0xFFE5D5D8), width: 1.5),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n?.confirmationText ?? 'I confirm that the information provided is correct and matches all official tribal records.',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF36151C),
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isConfirmed && !_isSubmitting
                              ? () async {
                                  try {
                                    await _submitApplicationToSupabase();
                                    if (mounted) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const ApplicationSubmittedScreen(),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    // Error handled in _submitApplicationToSupabase
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBrown,
                            disabledBackgroundColor: const Color(0xFFEBE3DD),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: const Color(0xFF4B2127),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isSubmitting 
                            ? const SizedBox(
                                height: 24, 
                                width: 24, 
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    l10n?.submitApplication ?? 'Submit Application',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward, size: 20),
                                ],
                              ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Footer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock_outline, size: 14, color: Color(0xFF4B2127)),
                          const SizedBox(width: 6),
                          Text(
                            l10n?.dbtEnabledUnderPfms ?? 'Direct Benefit Transfer (DBT) enabled under PFMS',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF4B2127),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.only(left: 72, right: 16),
      height: 1,
      color: const Color(0xFFF5F5F5),
    );
  }

  Widget _buildReadinessRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required AppLocalizations? l10n,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8DF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF4B2127), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF36151C),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF4B2127),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, color: Color(0xFF4B2127), size: 12),
                const SizedBox(width: 4),
                Text(
                  l10n?.readyBadge ?? 'Ready',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B2127),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5D5D8))),
      ),
      child: BottomNavigationBar(
        currentIndex: 1, // Applications tab
        onTap: (index) {},
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4B2127),
        unselectedItemColor: const Color(0xFF4B2127),
        selectedFontSize: 10,
        unselectedFontSize: 10,
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n?.navHome ?? 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.description_outlined),
            activeIcon: const Icon(Icons.description),
            label: l10n?.navApplications ?? 'Applied',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.lock_outline),
            activeIcon: const Icon(Icons.lock),
            label: l10n?.navDigiVault ?? 'DigiVault',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.payments_outlined),
            activeIcon: const Icon(Icons.payments),
            label: l10n?.navPayments ?? 'Payments',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n?.navProfile ?? 'Profile',
          ),
        ],
      ),
    );
  }
}
