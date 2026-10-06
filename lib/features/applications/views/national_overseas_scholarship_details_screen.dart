import 'package:flutter/material.dart';
import 'package:sih_app/features/applications/views/scholar_information_screen.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class NationalOverseasScholarshipDetailsScreen extends StatelessWidget {
  const NationalOverseasScholarshipDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const primaryRed = Color(0xFF5D2A33);
    const softPink = Color(0xFFF6EAEB);
    const textDark = Color(0xFF333333);
    const textMid = Color(0xFF666666);
    const borderColor = Color(0xFFE0E0E0);
    const greenColor = Color(0xFF2E7D32);
    const greenBg = Color(0xFFE8F5E9);

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFB),
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: borderColor, width: 1)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.arrow_back, color: primaryRed),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DHRITI PORTAL',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5),
                        ),
                        Text(
                          'Scholarship Details',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.g_translate, color: primaryRed, size: 24),
                  const SizedBox(width: 16),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: primaryRed,
                    child: const Icon(Icons.person, size: 20, color: Colors.white),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: greenBg, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 6, height: 6, decoration: BoxDecoration(color: greenColor, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text(
                            l10n?.potentiallyEligible ?? 'Potentially Eligible',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: greenColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Title
                    Text(
                      l10n?.nosScholarship ?? 'National Overseas\nScholarship (NOS)',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryRed, height: 1.2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ministry of Tribal Affairs • Scheme Code: MTA-NOS-2024',
                      style: TextStyle(fontSize: 12, color: textMid),
                    ),
                    const SizedBox(height: 24),

                    // Payment Mode Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: softPink.withOpacity(0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.verified_user_outlined, size: 16, color: primaryRed),
                              const SizedBox(width: 6),
                              Text(
                                'PAYMENT MODE',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryRed, letterSpacing: 0.5),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                child: Text('100% Govt. Funded', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: textDark)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Direct Benefit Transfer (DBT)',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Disbursed straight to beneficiary Aadhaar-linked accounts',
                            style: TextStyle(fontSize: 12, color: textMid, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Eligibility Requirements Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Eligibility Requirements',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: softPink, borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            '6 Criteria',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Eligibility List
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          _buildEligibilityItem(Icons.badge_outlined, 'ST Status', 'Must belong to a notified Scheduled Tribe community.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.school_outlined, 'Education', 'Must hold a Bachelor\'s degree with the minimum marks prescribed for Master\'s studies abroad.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.public_outlined, 'Foreign University', 'Must have admission to a Master\'s or Ph.D. program at an eligible foreign university.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.payments_outlined, 'Family Income', 'Family income from all sources must not exceed the prescribed cap.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.schedule_outlined, 'Age Limit', 'Must be within the maximum age prescribed for the scheme.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.account_balance_outlined, 'Aadhaar Seeded Account', 'Must have an active bank account linked to Aadhaar for DBT disbursals.', primaryRed, softPink, textDark, textMid),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Income Requirement
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: softPink.withOpacity(0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'INCOME REQUIREMENT',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryRed, letterSpacing: 0.5),
                              ),
                              Icon(Icons.currency_rupee, size: 16, color: primaryRed),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                'Up to ₹8.00 Lakh',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark),
                              ),
                              Text(
                                ' / annum',
                                style: TextStyle(fontSize: 12, color: textMid),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Computed across all gross family earnings for the previous fiscal cycle.',
                            style: TextStyle(fontSize: 12, color: textMid, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Education Requirement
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
                            decoration: BoxDecoration(color: softPink, borderRadius: BorderRadius.circular(8)),
                            child: Icon(Icons.public, color: primaryRed, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Master\'s / Ph.D. Abroad',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Eligible for postgraduate and doctoral studies at foreign universities.',
                                  style: TextStyle(fontSize: 12, color: textMid, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Required Documents
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Required Documents',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                        ),
                        Text(
                          'DIGITAL VERIFICATION',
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
                          _buildDocItem('ST Community Certificate', Icons.description_outlined, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Current Income Certificate', Icons.description_outlined, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Degree Marksheet', Icons.description_outlined, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Foreign University Admission Letter', Icons.description_outlined, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Valid Passport', Icons.description_outlined, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Bank Account / DBT Confirmation', Icons.description_outlined, primaryRed, softPink, textDark, textMid),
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
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, color: primaryRed, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Certificates can be automatically imported from DigiLocker using your Aadhaar during application step 2.',
                              style: TextStyle(fontSize: 12, color: textMid, height: 1.4),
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
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const JagoScreen()));
                    },
                    icon: Icon(Icons.chat_bubble_outline, size: 18, color: primaryRed),
                    label: Text(
                      'Ask JAGO',
                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryRed),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      side: BorderSide(color: Colors.transparent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      backgroundColor: softPink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ScholarInformationScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: primaryRed,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        l10n?.startApplication ?? 'Start Application',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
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
            decoration: BoxDecoration(color: softPink, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: primaryRed, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(fontSize: 12, color: textMid, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocItem(String title, IconData icon, Color primaryRed, Color softPink, Color textDark, Color textMid) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: primaryRed, size: 18),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 13, color: textDark, fontWeight: FontWeight.w500),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: softPink,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'REQUIRED',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: textMid),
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
