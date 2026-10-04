import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/eligibility/views/missing_documents_screen.dart';

class ScholarshipDetailsScreen extends StatelessWidget {
  const ScholarshipDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFFFFF);
    final roseCopper = const Color(0xFF4B2127);
    final textColor = const Color(0xFF2C151B);
    final textMid = const Color(0xFF4B2127);
    final greenColor = const Color(0xFF4C8561);
    final orangeColor = const Color(0xFFB56A49);
    final redColor = const Color(0xFFC04F4F);
    
    return Scaffold(
      backgroundColor: themeBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n?.navApplications ?? 'Applications',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: const Color(0xFFF9EEF0),
              radius: 18,
              child: Icon(Icons.person_outline, color: roseCopper, size: 20),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAD9DB)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.account_balance, size: 12, color: roseCopper),
                        const SizedBox(width: 6),
                        Text(
                          '${l10n?.ministryOfTribalAffairsSubtitle ?? 'MINISTRY OF TRIBAL AFFAIRS'} • ${l10n?.ay202425Pill ?? 'AY 2024-25'}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: textMid,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F2EC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFC8E0D2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_outline, size: 12, color: greenColor),
                          const SizedBox(width: 4),
                          Text(
                            'Highly Potential',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: greenColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Based on your profile and available documents.',
                      style: TextStyle(
                        fontSize: 12,
                        color: textMid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Eligibility Criteria Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ELIGIBILITY CRITERIA',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: greenColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 12, color: greenColor),
                        const SizedBox(width: 4),
                        Text(
                          '5 of 5 Passed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: greenColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAD9DB)),
                ),
                child: Column(
                  children: [
                    _buildCriteriaRow(l10n?.stStatus ?? 'ST Status', 'Verified Schedule Tribe identity', 'Verified', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildCriteriaRow(l10n?.education ?? 'Education', 'Class 11, 12, Degree & PG', 'Matches requirement', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildCriteriaRow(l10n?.familyIncome ?? 'Family Income', 'Annual income ≤ ₹2,50,000', 'Within required limit', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildCriteriaRow(l10n?.institution ?? 'Institution', 'Recognized AISHE code verified', 'Matches requirement', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildCriteriaRow('Previous Scholarship', 'Zero duplicate active benefits', 'No active scholarship', greenColor, textColor, textMid, isLast: true),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Required Documents Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'REQUIRED DOCUMENTS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9EEF0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEAD9DB)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sync, size: 12, color: textMid),
                        const SizedBox(width: 4),
                        Text(
                          'DigiVault Synced',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: textMid,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAD9DB)),
                ),
                child: Column(
                  children: [
                    _buildDocRow(Icons.badge_outlined, 'GOVT VERIFIED DOCUMENT', l10n?.stCertificateTitle ?? 'ST Certificate', 'Verified', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildDocRow(Icons.description_outlined, 'TEHSILDAR ISSUED', l10n?.incomeCertificateTitle ?? 'Income Certificate', 'Available', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildDocRow(Icons.school_outlined, 'PREVIOUS QUALIFYING EXAM', 'Recent Marksheet', 'Available', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildDocRow(Icons.error_outline, 'Bonafide / Admission Slip', 'Institution Certificate', 'Missing', redColor, textColor, textMid, isWarning: true),
                    _buildDivider(),
                    _buildDocRow(Icons.location_on_outlined, 'STATE RESIDENT RECORD', l10n?.docDomicileAndNationality ?? 'Domicile Certificate', 'Available', greenColor, textColor, textMid),
                    _buildDivider(),
                    _buildDocRow(Icons.account_balance_wallet_outlined, 'Aadhaar Seeding', l10n?.bankDbtLabel ?? 'Bank / DBT Details', 'Needs Verification', orangeColor, textColor, textMid, isWarning: true, isLast: true),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Action Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MissingDocumentsScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4B2127),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Add Missing Documents',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'You can add required documents now without leaving this application.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: textMid,
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF5F5F5),
    );
  }

  Widget _buildCriteriaRow(String title, String subtitle, String status, Color statusColor, Color textColor, Color textMid, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: textMid,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: statusColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 12, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocRow(IconData icon, String overline, String title, String status, Color statusColor, Color textColor, Color textMid, {bool isWarning = false, bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isWarning ? const Color(0xFFFDF7F4) : const Color(0xFFF9EEF0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: isWarning ? statusColor : textMid),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overline,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: textMid,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: statusColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isWarning ? Icons.warning_amber_rounded : Icons.check, size: 12, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
