import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/scholar_information_screen.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';

class TopClassScholarshipDetailsScreen extends StatelessWidget {
  const TopClassScholarshipDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryRed = const Color(0xFF5D2A33);
    final textDark = const Color(0xFF36151C);
    final textMid = const Color(0xFF5D2A33);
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
                  Row(
                    children: [
                      const Icon(Icons.account_balance, color: Color(0xFF5D2A33), size: 24),
                      const SizedBox(width: 12),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: primaryRed,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(16),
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
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      l10n?.topClassScholarship ?? 'Top Class Scholarship',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryRed),
                    ),
                    const SizedBox(height: 6),

                    // Subtitle
                    Text(
                      '${l10n?.mota ?? "Ministry of Tribal Affairs"} • Scheme Code: MTA-TCS-2024',
                      style: TextStyle(fontSize: 12, color: textMid),
                    ),
                    const SizedBox(height: 24),

                    // Civic Verification Card / Payment Mode
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.gpp_good_outlined, color: primaryRed, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    'PAYMENT MODE',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Text(
                                  '100% Govt. Funded',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textDark),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Direct Benefit Transfer (DBT)',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Disbursed straight to beneficiary Aadhaar-linked accounts',
                            style: TextStyle(fontSize: 12, color: textMid),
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: softPink,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor),
                          ),
                          child: Text(
                            '6 Criteria',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid),
                          ),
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
                          _buildEligibilityItem(Icons.groups_outlined, l10n?.stStatus ?? 'ST Status', 'Must belong to a notified Scheduled Tribe community.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.school_outlined, l10n?.education ?? 'Education', 'Must be admitted to an eligible degree course after Class 12 or graduation.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.account_balance_outlined, l10n?.institution ?? 'Institution', 'Must be enrolled in a premier institution notified under the scheme (IITs, NITs, IIMs and similar).', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.account_balance_wallet_outlined, l10n?.familyIncome ?? 'Family Income', 'Family income from all sources must not exceed the prescribed cap.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.call_split_outlined, 'Single Scholarship Rule', 'Applicant must not hold another concurrent state or central government scholarship.', primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildEligibilityItem(Icons.fingerprint, 'Aadhaar Seeded Account', 'Must have an active bank account linked to Aadhaar for DBT disbursals.', primaryRed, softPink, textDark, textMid),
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
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'INCOME REQUIREMENT',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5),
                              ),
                              Icon(Icons.currency_rupee, color: primaryRed, size: 16),
                            ],
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              text: 'Up to ₹8.00 Lakh',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark),
                              children: [
                                TextSpan(
                                  text: ' / annum',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal, color: textMid),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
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
                        color: softPink,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: themeBg, borderRadius: BorderRadius.circular(8)),
                            child: Icon(Icons.menu_book_outlined, color: primaryRed, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Degree Programs at Notified Institutions',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Eligible for undergraduate, postgraduate and integrated degree programs at notified premier institutions.',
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
                          _buildDocItem('Current Income Certificate', Icons.money, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Institution Admission Letter', Icons.mail_outline, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Qualifying Exam Marksheet or Rank Card', Icons.workspace_premium_outlined, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Fee Structure / Fee Receipt', Icons.receipt_long_outlined, primaryRed, softPink, textDark, textMid),
                          _buildDivider(borderColor),
                          _buildDocItem('Bank Account / DBT Confirmation', Icons.account_balance_outlined, primaryRed, softPink, textDark, textMid),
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
