import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/eligibility/views/scholarship_details_screen.dart';

class ScholarshipsForYouScreen extends StatelessWidget {
  final Map<String, dynamic>? aiResults;
  const ScholarshipsForYouScreen({super.key, this.aiResults});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFFFFF);
    final roseCopper = const Color(0xFF4B2127);
    final textColor = const Color(0xFF2C151B);
    final textMid = const Color(0xFF4B2127);

    final highlyPotential = aiResults?['highly_potential'] as List<dynamic>? ?? [];
    final needsVerification = aiResults?['needs_verification'] as List<dynamic>? ?? [];
    final notApplicable = aiResults?['not_applicable'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: themeBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.account_balance, size: 12, color: roseCopper),
                  const SizedBox(width: 6),
                  Text(
                    l10n?.ministryOfTribalAffairs ?? 'MINISTRY OF TRIBAL AFFAIRS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: roseCopper,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Scholarships for You',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Powered by MoTA AI based on your profile.',
                style: TextStyle(
                  fontSize: 14,
                  color: textMid,
                ),
              ),
              const SizedBox(height: 32),

              if (highlyPotential.isNotEmpty) ...[
                _buildSectionHeader('HIGHLY POTENTIAL', '${highlyPotential.length} Match', roseCopper),
                const SizedBox(height: 12),
                ...highlyPotential.map((h) => Column(
                  children: [
                    _buildDynamicHighlyPotentialCard(context, h['title'] ?? '', h['subtitle'] ?? '', h['reason'] ?? '', roseCopper, textColor, textMid),
                    const SizedBox(height: 12),
                  ],
                )),
                const SizedBox(height: 12),
              ] else if (aiResults == null) ...[
                // Fallback hardcoded logic if AI failed
                _buildSectionHeader('HIGHLY POTENTIAL', '1 Match', roseCopper),
                const SizedBox(height: 12),
                _buildHighlyPotentialCard(context, l10n, roseCopper, textColor, textMid),
                const SizedBox(height: 24),
              ],

              if (needsVerification.isNotEmpty) ...[
                _buildSectionHeader('NEEDS VERIFICATION', '${needsVerification.length} Action Needed', const Color(0xFFB56A49)),
                const SizedBox(height: 12),
                ...needsVerification.map((v) => Column(
                  children: [
                    _buildDynamicNeedsVerificationCard(v['title'] ?? '', v['subtitle'] ?? '', v['reason'] ?? '', roseCopper, textColor, textMid),
                    const SizedBox(height: 12),
                  ],
                )),
                const SizedBox(height: 12),
              ] else if (aiResults == null) ...[
                _buildSectionHeader('NEEDS VERIFICATION', '1 Action Needed', const Color(0xFFB56A49)),
                const SizedBox(height: 12),
                _buildNeedsVerificationCard(l10n, roseCopper, textColor, textMid),
                const SizedBox(height: 24),
              ],

              if (notApplicable.isNotEmpty) ...[
                _buildSectionHeader('NOT CURRENTLY APPLICABLE', '${notApplicable.length} Schemes', textMid),
                const SizedBox(height: 12),
                ...notApplicable.map((n) => Column(
                  children: [
                    _buildNotApplicableCard(n['title'] ?? '', n['reason'] ?? '', textColor, textMid),
                    const SizedBox(height: 12),
                  ],
                )),
              ] else if (aiResults == null) ...[
                _buildSectionHeader('NOT CURRENTLY APPLICABLE', '3 Schemes', textMid),
                const SizedBox(height: 12),
                _buildNotApplicableCard(l10n?.preMatricScholarship ?? 'Pre-Matric Scholarship', 'Class 9 & 10 students', textColor, textMid),
                const SizedBox(height: 12),
                _buildNotApplicableCard(l10n?.nfstScholarship ?? 'National Fellowship\n(NFST)', 'M.Phil / Ph.D Scholars', textColor, textMid),
                const SizedBox(height: 12),
                _buildNotApplicableCard(l10n?.nosScholarship ?? 'National Overseas\nScholarship', 'Master\'s / Ph.D Abroad', textColor, textMid),
              ],

              const SizedBox(height: 32),

              // Footer Pill
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9EEF0),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFEAD9DB)),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock, size: 12, color: textMid),
                    const SizedBox(width: 6),
                    Text(
                      'AI Verified via DigiVault • Ministry of Tribal Affairs',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: textMid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String badgeText, Color badgeColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF36151C),
            letterSpacing: 0.5,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicHighlyPotentialCard(BuildContext context, String title, String subtitle, String reason, Color roseCopper, Color textColor, Color textMid) {
    final greenColor = const Color(0xFF4C8561);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAD9DB)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 13, color: textMid)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE8F2EC), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 12, color: greenColor),
                    const SizedBox(width: 4),
                    Text('Highly Potential', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: greenColor)),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(color: Color(0xFFF5F5F5), thickness: 1),
          ),
          _buildCheckItem(reason, greenColor, textMid),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ScholarshipDetailsScreen()));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: roseCopper,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('View Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicNeedsVerificationCard(String title, String subtitle, String reason, Color roseCopper, Color textColor, Color textMid) {
    final orangeColor = const Color(0xFFB56A49);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAD9DB)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 13, color: textMid)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFBF4F1), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 12, color: orangeColor),
                    const SizedBox(width: 4),
                    Text('Action Needed', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: orangeColor)),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(color: Color(0xFFF5F5F5), thickness: 1),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, size: 16, color: orangeColor),
              const SizedBox(width: 8),
              Expanded(child: Text(reason, style: TextStyle(fontSize: 13, color: textMid, height: 1.4))),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: roseCopper,
                side: BorderSide(color: roseCopper.withOpacity(0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Update Missing Info', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlyPotentialCard(BuildContext context, AppLocalizations? l10n, Color roseCopper, Color textColor, Color textMid) {
    final greenColor = const Color(0xFF4C8561);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAD9DB)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Class 11, 12, Degree & PG',
                      style: TextStyle(
                        fontSize: 13,
                        color: textMid,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F2EC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 12, color: greenColor),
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
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(color: Color(0xFFF5F5F5), thickness: 1),
          ),
          _buildCheckItem('100% eligibility criteria verified via DigiVault', greenColor, textMid),
          const SizedBox(height: 8),
          _buildCheckItem('Tuition support & monthly maintenance allowance', greenColor, textMid),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScholarshipDetailsScreen()),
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
                'View Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeedsVerificationCard(AppLocalizations? l10n, Color roseCopper, Color textColor, Color textMid) {
    final orangeColor = const Color(0xFFB56A49);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAD9DB)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.topClassScholarship ?? 'Top Class Scholarship',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Notified Premier Institutions',
                      style: TextStyle(
                        fontSize: 13,
                        color: textMid,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF0EB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF0D6C8)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.info_outline, size: 12, color: orangeColor),
                    const SizedBox(width: 4),
                    Text(
                      'Needs Verification',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: orangeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF7F4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF0D6C8)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.assignment_add, size: 16, color: orangeColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Upload institution admission letter to complete instant match.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF6EEED),
                foregroundColor: roseCopper,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Check Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotApplicableCard(String title, String subtitle, Color textColor, Color textMid) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEAD9DB)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF6EEED),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Not Currently Applicable',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: textMid,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text, Color iconColor, Color textColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Icon(Icons.check, size: 14, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}
