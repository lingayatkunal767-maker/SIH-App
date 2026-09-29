import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class FamilyScholarshipsScreen extends StatelessWidget {
  const FamilyScholarshipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDFBF7);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(l10n),
                    const SizedBox(height: 20),
                    _buildSubHeader(context, l10n),
                    const SizedBox(height: 24),
                    _buildLedgerCard(l10n),
                    const SizedBox(height: 32),
                    _buildFamilyScholarshipsHeader(l10n),
                    const SizedBox(height: 16),
                    _buildMemberCard(
                      name: 'Pooja Gavit',
                      relation: l10n?.sisterLabel ?? 'SISTER',
                      statusLabel: l10n?.receivingLabel ?? 'RECEIVING',
                      statusColor: const Color(0xFFE8F5E9),
                      statusTextColor: const Color(0xFF2E7D32),
                      statusIcon: Icons.check_circle_outline,
                      scholarshipName: l10n?.preMatricScholarship ?? 'Pre-Matric Scholarship',
                      details: l10n?.class10School ?? 'Class 10 • Govt. Tribal High School',
                      bottomLabel: l10n?.annualSanction ?? 'ANNUAL SANCTION',
                      bottomValue: '₹8,000 / year',
                    ),
                    const SizedBox(height: 16),
                    _buildMemberCard(
                      name: 'Rahul Gavit',
                      relation: l10n?.selfLabel ?? 'SELF',
                      statusLabel: l10n?.receivingLabel ?? 'RECEIVING',
                      statusColor: const Color(0xFFE8F5E9),
                      statusTextColor: const Color(0xFF2E7D32),
                      statusIcon: Icons.check_circle_outline,
                      scholarshipName: l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                      details: l10n?.class12School ?? 'Class 12 • Govt. Tribal Higher Secondary',
                      bottomLabel: l10n?.annualSanction ?? 'ANNUAL SANCTION',
                      bottomValue: '₹20,000 / year',
                    ),
                    const SizedBox(height: 16),
                    _buildMemberCard(
                      name: 'Suresh Gavit',
                      relation: l10n?.brotherLabel ?? 'BROTHER',
                      statusLabel: l10n?.inProcessLabel ?? 'IN PROCESS',
                      statusColor: const Color(0xFFFFF8E1),
                      statusTextColor: const Color(0xFFD84315),
                      statusIcon: Icons.more_horiz,
                      scholarshipName: l10n?.nationalOverseas ?? 'National Overseas / Higher Education',
                      details: l10n?.undergrad1stYear ?? 'Undergraduate 1st Year • Tribal University',
                      bottomLabel: l10n?.currentStage ?? 'CURRENT STAGE',
                      bottomValue: l10n?.verificationWithDistrictOfficer ?? 'Verification with District Officer',
                      isOrangeBottomValue: true,
                    ),
                    const SizedBox(height: 32),
                    _buildFooter(l10n),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations? l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.motaStScholarship ?? 'MOTA ST SCHOLARSHIP',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: Color(0xFF5D3F2E),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n?.navProfile ?? 'Profile',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1E1E),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Color(0xFF1E1E1E)),
              onPressed: () {},
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFD6E2EB),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Center(
                child: Text('R', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D3F2E))),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildSubHeader(BuildContext context, AppLocalizations? l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
              children: [
                const Icon(Icons.arrow_back, size: 18, color: Color(0xFF5D3F2E)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    l10n?.backToProfile ?? 'Back to Profile',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF5D3F2E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8DFD5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            l10n?.rationIdLabel ?? 'RATION ID: MH-NDB-4921',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: Color(0xFF5D3F2E),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLedgerCard(AppLocalizations? l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFDF4ED),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.people, size: 16, color: Color(0xFF5D3F2E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n?.householdEntitlementLedger ?? 'HOUSEHOLD ENTITLEMENT LEDGER',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Color(0xFF5D3F2E),
                    ),
                  ),
                ),
                Text(
                  l10n?.fy2024_25 ?? 'FY 2024-25',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D3F2E),
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF4ED),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.totalDisbursed ?? 'TOTAL DISBURSED',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            color: Color(0xFF757575),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '₹48,000',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                            color: Color(0xFF5D3F2E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n?.directToLinkedAccounts ?? 'Direct to linked accounts',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF757575),
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFF5EBE4)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n?.pendingActions ?? 'PENDING ACTIONS',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                  color: Color(0xFF757575),
                                ),
                              ),
                            ),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD84315),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '1',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                            color: Color(0xFF1E1E1E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n?.verificationUnderway ?? 'Verification underway',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD84315),
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyScholarshipsHeader(AppLocalizations? l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.familyScholarshipsTitle ?? 'Family Scholarships',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n?.familyScholarshipsDesc ?? 'Scholarships linked to your family ration record',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF757575),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFDF4ED),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            l10n?.members4 ?? '4 MEMBERS',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              color: Color(0xFF5D3F2E),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberCard({
    required String name,
    required String relation,
    required String statusLabel,
    required Color statusColor,
    required Color statusTextColor,
    required IconData statusIcon,
    required String scholarshipName,
    required String details,
    required String bottomLabel,
    required String bottomValue,
    bool isOrangeBottomValue = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E1E1E),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDF4ED),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              relation,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                                color: Color(0xFF5D3F2E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 12, color: statusTextColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              color: statusTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  scholarshipName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D3F2E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFDFBF7),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  bottomLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: Color(0xFF5D3F2E),
                  ),
                ),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isOrangeBottomValue)
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(Icons.hourglass_bottom, size: 14, color: Color(0xFFD84315)),
                        ),
                      Flexible(
                        child: Text(
                          bottomValue,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isOrangeBottomValue ? const Color(0xFFD84315) : const Color(0xFF5D3F2E),
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(AppLocalizations? l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF4ED),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_user_outlined, size: 20, color: Color(0xFF5D3F2E)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n?.dataSyncedWithNationalPortal ?? 'Data synced with National Tribal Scholarship Portal and State Civil Supplies Database.',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF5D3F2E),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
