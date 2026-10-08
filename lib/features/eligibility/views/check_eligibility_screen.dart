import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/eligibility/views/checking_eligibility_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/student.dart';

class CheckEligibilityScreen extends StatefulWidget {
  const CheckEligibilityScreen({super.key});

  @override
  State<CheckEligibilityScreen> createState() => _CheckEligibilityScreenState();
}

class _CheckEligibilityScreenState extends State<CheckEligibilityScreen> {
  StudentModel? _student;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    final student = await SupabaseService.fetchStudent();
    if (mounted) {
      setState(() {
        _student = student;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDF9F7);
    final roseCopper = const Color(0xFF5D2A33);
    final darkRose = const Color(0xFF5D2A33);
    final textColor = const Color(0xFF2C151B);
    final textMid = const Color(0xFF5D2A33);

    return Scaffold(
      backgroundColor: themeBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.ministryOfTribalAffairs ?? 'MINISTRY OF TRIBAL AFFAIRS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: darkRose,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              l10n?.checkEligibility ?? 'Check Eligibility',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFFBE9EB),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.school, color: darkRose, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Banner
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEAEB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.layers, color: darkRose, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MINISTRY OF TRIBAL AFFAIRS • AY 2024–25',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: darkRose,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'DHRITI Unified Portal',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Title & Subtitle
                Text(
                  'Find scholarships that match your profile',
                  style: TextStyle(
                    fontSize: 26,
                    fontFamily: 'Times New Roman',
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'We check your DigiVault records against active Ministry schemes to determine eligibility instantly.',
                  style: TextStyle(
                    fontSize: 14,
                    color: textMid,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Your Profile Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.assignment_ind_outlined, color: darkRose, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                l10n?.yourInformationTitle ?? 'Your Profile',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCEAEB),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lock_outline, size: 12, color: darkRose),
                                const SizedBox(width: 4),
                                Text(
                                  'DigiVault Synced',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: darkRose,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _isLoading
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32.0),
                              child: Center(child: CircularProgressIndicator(color: Color(0xFF5D2A33))),
                            )
                          : Column(
                              children: [
                                _buildProfileRow('Community', _student?.tribeCommunity ?? 'Verified', Icons.people_outline, true),
                                const SizedBox(height: 8),
                                _buildProfileRow('Education', _student?.currentClassOrDegree ?? 'Available', Icons.school_outlined, true),
                                const SizedBox(height: 8),
                                _buildProfileRow('Income', _student?.annualIncome != null ? '₹${_student!.annualIncome!.toInt()}' : 'Available', Icons.account_balance_wallet_outlined, false),
                                if (_student?.academicDetails != null && _student!.academicDetails!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  _buildProfileRow('SSC (%)', '${_student!.academicDetails!['ssc_percentage']}%', Icons.grading, true),
                                  const SizedBox(height: 8),
                                  _buildProfileRow('HSC (%)', '${_student!.academicDetails!['hsc_percentage']}%', Icons.grading, true),
                                  const SizedBox(height: 8),
                                  _buildProfileRow('MHT-CET', '${_student!.academicDetails!['mht_cet_percentile']} %ile', Icons.score, true),
                                  const SizedBox(height: 8),
                                  _buildProfileRow('JEE Mains', '${_student!.academicDetails!['jee_mains_percentile']} %ile', Icons.score, true),
                                ] else ...[
                                  const SizedBox(height: 8),
                                  _buildProfileRow('Institution', _student?.currentInstituteId ?? 'Verified', Icons.business_outlined, false),
                                ],
                              ],
                            ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.verified_user_outlined, size: 14, color: darkRose),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Information verified securely from your student profile & DigiVault.',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: textMid,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Available Scholarship Schemes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.availableScholarships ?? 'Available Scholarship Schemes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEAEB),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '5 Schemes',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: darkRose,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Scholarship List
                _buildSchemeItem(l10n?.preMatricScholarship ?? 'Pre-Matric Scholarship', 'Class 9 & 10 students', Icons.school),
                _buildSchemeItem(l10n?.postMatricScholarship ?? 'Post-Matric Scholarship', 'Class 11, 12, Degree & PG', Icons.school_outlined),
                _buildSchemeItem(l10n?.topClassScholarship ?? 'Top Class Scholarship', 'Notified Premier Institutions', Icons.workspace_premium),
                _buildSchemeItem(l10n?.nfstScholarship ?? 'National Fellowship (NFST)', 'M.Phil / Ph.D Scholars', Icons.menu_book),
                _buildSchemeItem(l10n?.nosScholarship ?? 'National Overseas Scholarship', 'Master\'s / Ph.D Abroad', Icons.public),
                
                const SizedBox(height: 32),
                
                // Footer
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CheckingEligibilityScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: roseCopper,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Check My Eligibility',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, size: 12, color: darkRose),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Checks eligibility using your verified DigiVault records.',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'PROTECTED BY NATIONAL SCHOLARSHIP PORTAL (NSP) PROTOCOL',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: textMid,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow(String title, String status, IconData icon, bool isVerified) {
    final darkRose = const Color(0xFF5D2A33);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF9F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(icon, size: 16, color: darkRose),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2C151B),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFCEAEB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isVerified ? Icons.check_circle_outline : Icons.check, 
                    size: 12, 
                    color: darkRose
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: darkRose,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchemeItem(String title, String subtitle, IconData icon) {
    final darkRose = const Color(0xFF5D2A33);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2C151B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5D2A33),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFCEAEB),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: darkRose, size: 20),
          ),
        ],
      ),
    );
  }
}
