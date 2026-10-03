import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/profile/views/profile_screen.dart';
import 'package:sih_app/features/applications/views/applications_screen.dart';
import 'package:sih_app/features/applications/views/new_application_screen.dart';
import 'package:sih_app/features/applications/views/application_details_screen.dart';
import 'package:sih_app/features/applications/views/check_scholarship_status_screen.dart';
import 'package:sih_app/features/documents/views/document_provisioning_screen.dart';
import 'package:sih_app/features/documents/views/digivault_screen.dart';
import 'package:sih_app/features/profile/views/notifications_screen.dart';
import 'package:sih_app/features/payments/views/payments_screen.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;

  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _lightBrown = Color(0xFF6D4C41);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _borderColor = Color(0xFFEDE0D6);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textMid = Color(0xFF555555);
  static const Color _textLight = Color(0xFF9E9E9E);
  static const Color _green = Color(0xFF2E7D32);
  static const Color _greenBg = Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_selectedIndex == 1) {
      return ApplicationsScreen(
        onNavigate: (index) => setState(() => _selectedIndex = index),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _bgColor,
        body: SafeArea(
          child: _buildBody(l10n),
        ),
        bottomNavigationBar: _buildBottomNav(l10n),
        floatingActionButton: _selectedIndex == 0 ? const JagoHomeFab() : null,
      ),
    );
  }

  Widget _buildBody(AppLocalizations? l10n) {
    if (_selectedIndex == 4) return const ProfileScreen();
    if (_selectedIndex == 2) return _buildDigiVaultTab(l10n);
    if (_selectedIndex == 3) {
      return PaymentsScreen(
        onNavigate: (index) => setState(() => _selectedIndex = index),
      );
    }
    return _buildHomeTab(l10n);
  }

  // ─── HOME TAB ────────────────────────────────────────────────────────────

  Widget _buildHomeTab(AppLocalizations? l10n) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopBar(l10n),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  l10n?.academicYear ?? 'ACADEMIC YEAR 2024–25',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: _textLight,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n?.scholarPortal ?? 'Scholar Portal',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: _textDark,
                          fontFamily: 'serif',
                        ),
                      ),
                    ),
                    _buildDbtBadge(l10n),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n?.motaDirectMandate ?? 'Ministry of Tribal Affairs Direct Mandate',
                  style: const TextStyle(
                    fontSize: 11,
                    color: _textLight,
                  ),
                ),
                const SizedBox(height: 8),

                // Active Application Card
                _buildActiveApplicationCard(l10n),
                const SizedBox(height: 12),

                // Available Scholarships
                _buildSectionHeader(
                  l10n?.availableScholarships ?? 'Available Scholarships',
                  trailing: _buildPill(l10n?.schemesCount ?? '5 Schemes', _softPeach, _brown),
                  action: _buildTextAction(l10n?.viewAll ?? 'View All', () {}),
                ),
                const SizedBox(height: 8),
                _buildScholarshipCarousel(l10n),
                const SizedBox(height: 20),

                // Application Health
                _buildHealthCard(l10n),
                const SizedBox(height: 24),

                // Quick Actions
                _buildSectionHeader(
                  l10n?.quickActions ?? 'Quick Actions',
                  trailing: Text(
                    l10n?.directServices ?? 'Direct Services',
                    style: const TextStyle(fontSize: 11, color: _textLight),
                  ),
                ),
                const SizedBox(height: 12),
                _buildQuickActions(l10n),
                const SizedBox(height: 24),

                // Latest Updates
                _buildSectionHeader(
                  l10n?.latestUpdates ?? 'Latest Updates',
                  action: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      l10n?.markAllRead ?? 'Mark all read',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _brown,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildLatestUpdates(l10n),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(AppLocalizations? l10n) {
    return Container(
      color: _bgColor,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: _brown,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'RG',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rahul Gavit',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                Text(
                  l10n?.motaScholar ?? 'MoTA Scholar',
                  style: const TextStyle(fontSize: 11, color: _textLight),
                ),
              ],
            ),
          ),
          // Notification bell
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsScreen()),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _cardBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: _borderColor),
                  ),
                  child: const Icon(Icons.notifications_none, size: 20, color: _textDark),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: _bgColor, width: 1.5),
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

  Widget _buildDbtBadge(AppLocalizations? l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _greenBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            l10n?.dbtLinked ?? 'DBT Linked',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: _green,
            ),
          ),
        ],
      ),
    );
  }

  // ─── ACTIVE APPLICATION CARD ──────────────────────────────────────────────

  Widget _buildActiveApplicationCard(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Post-Matric Scholarship Card
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ApplicationDetailsScreen()),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.applicationIdShort ?? 'APPLICATION #MOTA-24-08172',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _textLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    _buildPill(l10n?.onTrack ?? 'On track', _greenBg, _green),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n?.attestedByNodal ?? 'Attested by District Nodal Officer · awaiting sanction',
                  style: const TextStyle(fontSize: 12, color: _textLight),
                ),
                const SizedBox(height: 12),
                _buildProgressStepper(l10n),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // 2 & 3. Action Needed & Expected Amount Cards
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildStatusCardWithShadow(
                  title: 'ACTION NEEDED',
                  value: '1',
                  valueUnit: l10n?.doc ?? 'doc',
                  valueColor: _brown,
                  actionText: 'Income certificate needs correction',
                  actionLink: l10n?.fixDocument ?? 'Fix document',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ApplicationDetailsScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatusCardWithShadow(
                  title: l10n?.expectedAmount ?? 'EXPECTED AMOUNT',
                  value: '₹48,000',
                  valueColor: _textDark,
                  actionText: l10n?.sanctionInProgress ?? 'Sanction in progress',
                  actionLink: l10n?.viewBreakdown ?? 'View breakdown',
                  onTap: () {},
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCardWithShadow({
    required String title,
    required String value,
    String? valueUnit,
    required Color valueColor,
    required String actionText,
    required String actionLink,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: _textLight,
                letterSpacing: 0.5,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: valueColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (valueUnit != null) ...[
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      valueUnit,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _textLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              actionText,
              style: const TextStyle(
                fontSize: 11,
                color: _textMid,
                height: 1.3,
              ),
            ),
            const Spacer(),
            Text(
              actionLink,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _brown,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressStepper(AppLocalizations? l10n) {
    final steps = [
      l10n?.stepApplied ?? 'Applied',
      l10n?.stepSchoolVerified ?? 'School\nverified',
      l10n?.stepDistrictAttested ?? 'District\nattested',
      l10n?.stepSanction ?? 'Sanction',
      l10n?.stepPaid ?? 'Paid',
    ];
    final completedCount = 3;

    return Row(
      children: List.generate(steps.length, (i) {
        final isCompleted = i < completedCount;
        final isCurrent = i == completedCount;
        final isLast = i == steps.length - 1;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    // Circle
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? _green
                            : isCurrent
                                ? _brown
                                : const Color(0xFFE0E0E0),
                        shape: BoxShape.circle,
                        border: isCurrent
                            ? Border.all(color: _brown, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: isCompleted
                            ? const Icon(Icons.check, size: 12, color: Colors.white)
                            : isCurrent
                                ? Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                : Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFBDBDBD),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      steps[i],
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: isCompleted || isCurrent ? _textDark : _textLight,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Container(
                  height: 2,
                  width: 8,
                  color: i < completedCount - 1 ? _green : const Color(0xFFE0E0E0),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ─── SCHOLARSHIP CAROUSEL ─────────────────────────────────────────────────

  Widget _buildScholarshipCarousel(AppLocalizations? l10n) {
    final scholarships = [
      _ScholarshipData(
        title: l10n?.preMatricScholarship ?? 'Pre-Matric Scholarship',
        subtitle: l10n?.class9and10 ?? 'Class 9 & 10',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _softPeach,
        badgeTextColor: _brown,
        icon: Icons.school_outlined,
        actionText: l10n?.apply ?? 'Apply →',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
        subtitle: l10n?.class11and12 ?? 'Class 11, 12 & Degree',
        badge: l10n?.underVerification ?? 'Under Verification',
        badgeColor: const Color(0xFFFFF3E0),
        badgeTextColor: const Color(0xFFE65100),
        icon: Icons.fact_check_outlined,
        actionText: l10n?.track ?? 'Track →',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckScholarshipStatusScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.topClassScholarship ?? 'Top Class Scholarship',
        subtitle: l10n?.higherEducation ?? 'Higher Education',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _softPeach,
        badgeTextColor: _brown,
        icon: Icons.star_border_outlined,
        actionText: l10n?.apply ?? 'Apply →',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.nfstScholarship ?? 'National Fellowship (NFST)',
        subtitle: l10n?.researchScholars ?? 'Research Scholars',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _softPeach,
        badgeTextColor: _brown,
        icon: Icons.science_outlined,
        actionText: l10n?.apply ?? 'Apply →',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.nosScholarship ?? 'National Overseas Scholarship',
        subtitle: l10n?.studyAbroad ?? 'Study Abroad',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _softPeach,
        badgeTextColor: _brown,
        icon: Icons.flight_takeoff_outlined,
        actionText: l10n?.apply ?? 'Apply →',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
    ];

    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: scholarships.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final s = scholarships[index];
          return _buildScholarshipCard(s);
        },
      ),
    );
  }

  Widget _buildScholarshipCard(_ScholarshipData s) {
    return GestureDetector(
      onTap: s.onAction,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: _softPeach, shape: BoxShape.circle),
                  child: Icon(s.icon, size: 14, color: _brown),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                    decoration: BoxDecoration(
                      color: s.badgeColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      s.badge,
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: s.badgeTextColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              s.title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _textDark,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              s.subtitle,
              style: const TextStyle(fontSize: 10, color: _textLight),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 8),
            Text(
              s.actionText,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _brown,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── APPLICATION HEALTH ───────────────────────────────────────────────────

  Widget _buildHealthCard(AppLocalizations? l10n) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ApplicationDetailsScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_outlined, color: _brown, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      l10n?.applicationHealth ?? 'Application Health',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                  ],
                ),
                _buildPill(l10n?.actionItemsCount ?? '2 Action Items', const Color(0xFFFFF3E0), const Color(0xFFBF360C)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n?.healthIssueDesc ?? 'Awaiting updated FY 24-25 income certificate & Bank NPCI seeding check.',
              style: const TextStyle(fontSize: 13, color: _textMid, height: 1.5),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  l10n?.resolveIssues ?? 'Resolve Issues',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _brown,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward, size: 14, color: _brown),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── QUICK ACTIONS ────────────────────────────────────────────────────────

  Widget _buildQuickActions(AppLocalizations? l10n) {
    return Column(
      children: [
        _buildActionTile(
          icon: Icons.task_alt_outlined,
          title: l10n?.checkEligibility ?? 'Check Eligibility',
          subtitle: l10n?.seeMatchingTribalSchemes ?? 'See matching tribal schemes',
          onTap: () => setState(() => _selectedIndex = 1),
        ),
        const SizedBox(height: 10),
        _buildActionTile(
          icon: Icons.edit_document,
          title: l10n?.applyForScholarship ?? 'Apply for Scholarship',
          subtitle: l10n?.startNewApplication ?? 'Start a new application',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
          },
        ),
        const SizedBox(height: 10),
        _buildActionTile(
          icon: Icons.mic_none,
          title: l10n?.jago ?? 'JAGO',
          subtitle: l10n?.jagoDesc ?? 'Personalized scholarship guidance',
          trailing: const Icon(Icons.graphic_eq, size: 20, color: _brown),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const JagoScreen()));
          },
        ),
        const SizedBox(height: 10),
        _buildActionTile(
          icon: Icons.radar_outlined,
          title: l10n?.trackStatus ?? 'Track Status',
          subtitle: l10n?.checkYourApplication ?? 'Check your application',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckScholarshipStatusScreen()));
          },
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: _softPeach, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: _brown),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 12, color: _textLight)),
                ],
              ),
            ),
            trailing ?? const Icon(Icons.arrow_forward, size: 18, color: _textLight),
          ],
        ),
      ),
    );
  }

  // ─── LATEST UPDATES ───────────────────────────────────────────────────────

  Widget _buildLatestUpdates(AppLocalizations? l10n) {
    final updates = [
      _UpdateData(
        icon: Icons.attach_file_outlined,
        iconBg: const Color(0xFFF3E8DF),
        iconColor: _brown,
        title: l10n?.uploadRequiredDoc ?? 'Upload Required Document',
        time: l10n?.twoHoursAgo ?? '2h ago',
        desc: l10n?.uploadDocDesc ?? 'Income certificate pending verification by District Officer.',
      ),
      _UpdateData(
        icon: Icons.check_circle_outline,
        iconBg: _greenBg,
        iconColor: _green,
        title: l10n?.applicationVerified ?? 'Application Verified',
        time: l10n?.yesterday ?? 'Yesterday',
        desc: l10n?.appVerifiedDesc ?? 'Post-Matric application verified by Govt. Tribal High School, Nandurbar.',
      ),
      _UpdateData(
        icon: Icons.account_balance_outlined,
        iconBg: const Color(0xFFE3F2FD),
        iconColor: const Color(0xFF1565C0),
        title: l10n?.dbtPaymentUpdate ?? 'DBT Payment Update',
        time: l10n?.threeDaysAgo ?? '3 days ago',
        desc: l10n?.dbtPaymentDesc ?? 'Aadhaar-seeded bank account validation completed successfully via NPCI.',
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: List.generate(updates.length, (i) {
          return Column(
            children: [
              _buildUpdateItem(updates[i]),
              if (i < updates.length - 1)
                const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF0E5DE)),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildUpdateItem(_UpdateData u) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(color: u.iconBg, shape: BoxShape.circle),
            child: Icon(u.icon, size: 17, color: u.iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        u.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(u.time, style: const TextStyle(fontSize: 11, color: _textLight)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  u.desc,
                  style: const TextStyle(fontSize: 12, color: _textMid, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, size: 18, color: _textLight),
        ],
      ),
    );
  }

  // ─── HELPERS ──────────────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, {Widget? trailing, Widget? action}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: _textDark,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing],
        const Spacer(),
        if (action != null) action,
      ],
    );
  }


  Widget _buildPill(String text, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor),
      ),
    );
  }

  Widget _buildTextAction(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Text(text,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold, color: _brown)),
          const SizedBox(width: 2),
          const Icon(Icons.arrow_forward, size: 13, color: _brown),
        ],
      ),
    );
  }

  // ─── PLACEHOLDER TABS ─────────────────────────────────────────────────────

  Widget _buildDigiVaultTab(AppLocalizations? l10n) {
    return const DigivaultScreen();
  }

  Widget _buildPaymentsTab(AppLocalizations? l10n) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: _softPeach, shape: BoxShape.circle),
              child: const Icon(Icons.payments_outlined, size: 40, color: _brown),
            ),
            const SizedBox(height: 16),
            const Text(
              'Payments',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textDark),
            ),
            const SizedBox(height: 8),
            const Text(
              'Payment history will appear here',
              style: TextStyle(fontSize: 14, color: _textLight),
            ),
          ],
        ),
      ),
    );
  }

  // ─── BOTTOM NAV ───────────────────────────────────────────────────────────

  Widget _buildBottomNav(AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: _cardBg,
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: _cardBg,
        selectedItemColor: _brown,
        unselectedItemColor: _textLight,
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
            label: l10n?.navApplications ?? 'Applications',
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

// ─── DATA MODELS ─────────────────────────────────────────────────────────────

class _ScholarshipData {
  final String title, subtitle, badge, actionText;
  final Color badgeColor, badgeTextColor;
  final IconData icon;
  final VoidCallback onAction;

  const _ScholarshipData({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.icon,
    required this.actionText,
    required this.onAction,
  });
}

class _UpdateData {
  final IconData icon;
  final Color iconBg, iconColor;
  final String title, time, desc;

  const _UpdateData({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.time,
    required this.desc,
  });
}
