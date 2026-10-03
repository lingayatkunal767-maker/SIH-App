import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/scholar_information_screen.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';

class ScholarshipDetailsScreen extends StatelessWidget {
  const ScholarshipDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryRed = const Color(0xFF7A3E48);
    final textDark = const Color(0xFF36151C);
    final textMid = const Color(0xFF7A5C61);
    final softPink = const Color(0xFFFBE9EB);
    final borderColor = const Color(0xFFE5D5D8);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Icon(Icons.arrow_back, color: textDark),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DHRITI PORTAL',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5),
                          ),
                          Text(
                            l10n?.scholarshipDetails ?? 'Scholarship Details',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: softPink,
                      shape: BoxShape.circle,
                      border: Border.all(color: borderColor),
                    ),
                    child: Center(
                      child: Icon(Icons.account_balance, color: primaryRed, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n?.potentiallyEligible ?? 'Potentially Eligible',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textDark),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Title
                    Text(
                      l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'serif', color: textDark),
                    ),
                    const SizedBox(height: 4),

                    // Subtitle
                    Text(
                      '${l10n?.mota ?? "Ministry of Tribal Affairs"} • Scheme Code: MTA-PMS-2024',
                      style: TextStyle(fontSize: 12, color: textMid),
                    ),
                    const SizedBox(height: 16),

                    // Civic Verification Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.verified_outlined, color: primaryRed, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CIVIC VERIFICATION',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5),
                                ),
                                Text(
                                  'Direct Benefit Transfer (DBT)',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            color: const Color(0xFFFFD4D9),
                            child: Text(
                              '100% Gov\nFunded',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section: Eligibility Requirements
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Eligibility Requirements',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                        ),
                        Text(
                          '6 Criteria',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          _buildEligibilityItem(Icons.badge_outlined, l10n?.stStatus ?? 'ST Status', 'Must belong to a notified Scheduled Tribe community.', primaryRed, softPink, textDark, textMid),
                          _buildEligibilityItem(Icons.school_outlined, l10n?.education ?? 'Education', 'Must have passed Matriculation / Higher Secondary or higher and be enrolled in a recognized post-matric course.', primaryRed, softPink, textDark, textMid),
                          _buildEligibilityItem(Icons.account_balance_outlined, l10n?.institution ?? 'Institution', 'Must be currently enrolled in an AISHE or state-recognized institution.', primaryRed, softPink, textDark, textMid),
                          _buildEligibilityItem(Icons.payments_outlined, l10n?.familyIncome ?? 'Family Income', 'Family income from all combined sources must not exceed prescribed caps.', primaryRed, softPink, textDark, textMid),
                          _buildEligibilityItem(Icons.gpp_good_outlined, 'Single Scholarship Rule', 'Applicant must not hold another concurrent state or central government scholarship.', primaryRed, softPink, textDark, textMid),
                          _buildEligibilityItem(Icons.account_balance_wallet_outlined, 'Aadhaar Seeded Account', 'Must have an active scheduled-bank account linked to Aadhaar for DBT disbursals.', primaryRed, softPink, textDark, textMid),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section: Income Requirement
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INCOME REQUIREMENT',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              text: 'Up to ₹2.50 Lakh',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark),
                              children: [
                                TextSpan(
                                  text: ' / annum',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: textMid),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Computed across all gross family earnings for the previous fiscal cycle.',
                            style: TextStyle(fontSize: 12, color: textMid),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section: Education Requirement
                    Text(
                      'Education Requirement',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: softPink, shape: BoxShape.circle),
                            child: Icon(Icons.receipt_long_outlined, color: primaryRed, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Post-matriculation / Post-secondary Course',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Eligible for Class 11, Class 12, ITI, Polytechnic, Diploma, Undergraduate & Postgraduate degree programs.',
                                  style: TextStyle(fontSize: 12, color: textMid),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section: Required Documents
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Required Documents',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                        ),
                        Text(
                          'Digital Verification',
                          style: TextStyle(fontSize: 10, color: textMid),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          _buildDocItem('ST Community Certificate', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Current Income Certificate', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Domicile / Residence Certificate', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Qualifying Exam Marksheet', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Class 10 Passing Certificate', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Bank Account / DBT Confirmation', primaryRed, softPink, textDark, textMid),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Info box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, color: primaryRed, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Certificates can be automatically imported from DigiLocker using your Aadhaar during application step 2.',
                              style: TextStyle(fontSize: 12, color: textMid),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Bottom Actions
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: borderColor)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const JagoScreen()));
                      },
                      icon: Icon(Icons.chat_bubble_outline, size: 18, color: primaryRed),
                      label: Text(
                        'Ask JAGO',
                        style: TextStyle(fontWeight: FontWeight.bold, color: primaryRed),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: primaryRed),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ScholarInformationScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: primaryRed,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        l10n?.startApplication ?? 'Start Application',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEligibilityItem(IconData icon, String title, String desc, Color primaryRed, Color softPink, Color textDark, Color textMid) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: softPink, shape: BoxShape.circle),
            child: Icon(icon, color: primaryRed, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(fontSize: 12, color: textMid),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocItem(String title, Color primaryRed, Color softPink, Color textDark, Color textMid) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 13, color: textDark),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: softPink,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'REQUIRED',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: primaryRed),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(Color borderColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, color: borderColor.withOpacity(0.5)),
    );
  }
}
