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
import 'package:sih_app/features/eligibility/views/eligibility_radar_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;

  static const Color _primaryRed = Color(0xFF7A3E48);
  static const Color _bgColor = Color(0xFFFFF5F6);
  static const Color _cardBg = Colors.white;
  static const Color _softPink = Color(0xFFFBE9EB);
  static const Color _borderColor = Color(0xFFE5D5D8);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF7A5C61);
  static const Color _textLight = Color(0xFF9E9E9E);
  static const Color _green = Color(0xFF2E7D32);
  static const Color _greenBg = Color(0xFFE8F5E9);
  
  Offset _jagoPosition = const Offset(280, 600);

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
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: _bgColor,
            body: SafeArea(
              child: _buildBody(l10n),
            ),
            bottomNavigationBar: _buildBottomNav(l10n),
          ),
          if (_selectedIndex == 0)
            Positioned(
              left: _jagoPosition.dx,
              top: _jagoPosition.dy,
              child: Draggable(
                feedback: Material(
                  color: Colors.transparent,
                  child: _buildJagoFab(),
                ),
                childWhenDragging: const SizedBox.shrink(),
                onDragEnd: (details) {
                  setState(() {
                    _jagoPosition = details.offset;
                  });
                },
                child: _buildJagoFab(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildJagoFab() {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const JagoScreen()));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _primaryRed,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: _primaryRed.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mic, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('JAGO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
            SizedBox(width: 6),
            Icon(Icons.graphic_eq, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations? l10n) {
    if (_selectedIndex == 4) return const ProfileScreen();
    if (_selectedIndex == 2) return const DigivaultScreen();
    if (_selectedIndex == 3) {
      return PaymentsScreen(
        onNavigate: (index) => setState(() => _selectedIndex = index),
      );
    }
    return _buildHomeTab(l10n);
  }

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
                const SizedBox(height: 16),
                // Header
                Text(
                  l10n?.academicYear ?? 'ACADEMIC YEAR 2024–25',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: _textMid,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n?.scholarPortal ?? 'Scholar Portal',
                        style: const TextStyle(
                          fontSize: 24,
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
                    color: _textMid,
                  ),
                ),
                const SizedBox(height: 16),

                // Top Cards
                _buildTopCards(l10n),
                const SizedBox(height: 20),

                // Available Scholarships
                _buildSectionHeader(
                  l10n?.availableScholarships ?? 'Available Scholarships',
                  trailing: _buildPill(l10n?.schemesCount ?? '5 Schemes', _softPink, _primaryRed),
                  action: _buildTextAction(l10n?.viewAll ?? 'View All', () {}),
                ),
                const SizedBox(height: 12),
                _buildScholarshipCarousel(l10n),
                const SizedBox(height: 24),

                // Application Health
                _buildHealthCard(l10n),
                const SizedBox(height: 24),

                // Quick Actions
                _buildSectionHeader(
                  l10n?.quickActions ?? 'Quick Actions',
                  action: Text(
                    l10n?.directServices ?? 'Direct Services',
                    style: const TextStyle(fontSize: 11, color: _textMid),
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
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _textMid,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildLatestUpdates(l10n),
                const SizedBox(height: 80), // Padding for FAB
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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: _primaryRed,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'RG',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rahul Gavit',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.check_circle, size: 12, color: _green),
                    const SizedBox(width: 4),
                    Text(
                      l10n?.motaScholar ?? 'MoTA Scholar',
                      style: const TextStyle(fontSize: 11, color: _textMid, fontWeight: FontWeight.w500),
                    ),
                  ],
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
                const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.notifications_none, color: _textDark, size: 24),
                ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _greenBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _green.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 8, color: _green),
          const SizedBox(width: 4),
          Text(
            l10n?.dbtLinked ?? 'DBT Linked',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _green),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCards(AppLocalizations? l10n) {
    return Row(
      children: [
        // Left Card: Check Eligibility
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => EligibilityRadarScreen()));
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
                  const Icon(Icons.edit_square, color: _primaryRed, size: 20),
                  const SizedBox(height: 16),
                  Text(
                    l10n?.checkEligibility ?? 'Check Eligibility',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Find matching\nschemes',
                    style: TextStyle(
                      fontSize: 11,
                      color: _textMid,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _primaryRed,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Check',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Right Card: Expected Grant
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _softPink,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.currency_rupee, color: _primaryRed, size: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Not Started',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: _primaryRed,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'EXPECTED GRANT',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: _textMid,
                    letterSpacing: 0.5,
                  ),
                ),
                const Text(
                  '₹0',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Post-Matric AY 2024–25',
                  style: TextStyle(
                    fontSize: 10,
                    color: _textMid,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                const Text(
                  'View details',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _primaryRed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── SCHOLARSHIP CAROUSEL ─────────────────────────────────────────────────

  Widget _buildScholarshipCarousel(AppLocalizations? l10n) {
    final scholarships = [
      _ScholarshipData(
        title: l10n?.preMatricScholarship ?? 'Pre-Matric Scholarship',
        subtitle: l10n?.class9and10 ?? 'Class 9 & 10',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _greenBg,
        badgeTextColor: _green,
        icon: Icons.school_outlined,
        actionText: l10n?.apply ?? 'Apply',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
        subtitle: l10n?.class11and12 ?? 'Class 11, 12 & Degree',
        badge: l10n?.underVerification ?? 'Under Verification',
        badgeColor: _softPink,
        badgeTextColor: _primaryRed,
        icon: Icons.description_outlined,
        actionText: l10n?.track ?? 'Track',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckScholarshipStatusScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.topClassScholarship ?? 'Top Class Scholarship',
        subtitle: l10n?.higherEducation ?? 'Higher Education',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _greenBg,
        badgeTextColor: _green,
        icon: Icons.star_border_outlined,
        actionText: l10n?.apply ?? 'Apply',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.nfstScholarship ?? 'National Fellowship (NFST)',
        subtitle: l10n?.researchScholars ?? 'Research Scholars',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _greenBg,
        badgeTextColor: _green,
        icon: Icons.science_outlined,
        actionText: l10n?.apply ?? 'Apply',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
      _ScholarshipData(
        title: l10n?.nosScholarship ?? 'National Overseas Scholarship',
        subtitle: l10n?.studyAbroad ?? 'Study Abroad',
        badge: l10n?.potentiallyEligible ?? 'Potentially Eligible',
        badgeColor: _greenBg,
        badgeTextColor: _green,
        icon: Icons.flight_takeoff_outlined,
        actionText: l10n?.apply ?? 'Apply',
        onAction: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
        },
      ),
    ];

    return SizedBox(
      height: 150,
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
        width: 160,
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
                Icon(s.icon, size: 20, color: _textDark),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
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
              ],
            ),
            const SizedBox(height: 12),
            Text(
              s.title,
              style: const TextStyle(
                fontSize: 13,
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
              style: const TextStyle(fontSize: 11, color: _textMid),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _primaryRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                s.actionText,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _primaryRed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthCard(AppLocalizations? l10n) {
    return Container(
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
              Text(
                l10n?.applicationHealth ?? 'Application Health',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
              _buildPill(l10n?.actionItemsCount ?? '2 Action Items', const Color(0xFFFFF3E0), const Color(0xFFE65100)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n?.healthIssueDesc ?? 'Awaiting updated FY 24–25 income certificate & Bank NPCI seeding check.',
            style: const TextStyle(
              fontSize: 11,
              color: _textMid,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {},
              child: Text(
                l10n?.resolveIssues ?? 'Resolve Issues',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _primaryRed,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(AppLocalizations? l10n) {
    return Column(
      children: [
        _buildActionTile(
          icon: Icons.edit_square,
          title: l10n?.checkEligibility ?? 'Check Eligibility',
          subtitle: l10n?.seeMatchingTribalSchemes ?? 'See matching tribal schemes',
          onTap: () {},
        ),
        _buildActionTile(
          icon: Icons.article_outlined,
          title: l10n?.applyForScholarship ?? 'Apply for Scholarship',
          subtitle: l10n?.startNewApplication ?? 'Start a new application',
          onTap: () {},
        ),
        _buildActionTile(
          icon: Icons.mic_none,
          title: 'JAGO',
          subtitle: l10n?.jagoDesc ?? 'Personalized scholarship guidance',
          trailing: const Icon(Icons.graphic_eq, color: _primaryRed, size: 20),
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const JagoScreen()));
          },
        ),
        _buildActionTile(
          icon: Icons.access_time,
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
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
        ),
        child: Row(
          children: [
            Icon(icon, color: _primaryRed, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: _textMid,
                    ),
                  ),
                ],
              ),
            ),
            trailing ?? const Icon(Icons.chevron_right, color: _textMid, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLatestUpdates(AppLocalizations? l10n) {
    return Column(
      children: [
        _buildUpdateTile(
          icon: Icons.upload_file,
          title: l10n?.uploadRequiredDoc ?? 'Upload Required Document',
          time: l10n?.twoHoursAgo ?? '2h ago',
          desc: l10n?.uploadDocDesc ?? 'Income certificate pending verification by District Officer.',
        ),
        _buildUpdateTile(
          icon: Icons.check,
          iconColor: Colors.green,
          title: l10n?.applicationVerified ?? 'Application Verified',
          time: l10n?.yesterday ?? 'Yesterday',
          desc: l10n?.appVerifiedDesc ?? 'Post-Matric application verified by Govt. Tribal High School, Nandurbar.',
        ),
        _buildUpdateTile(
          icon: Icons.account_balance,
          title: l10n?.dbtPaymentUpdate ?? 'DBT Payment Update',
          time: l10n?.threeDaysAgo ?? '3 days ago',
          desc: l10n?.dbtPaymentDesc ?? 'Aadhaar-seeded bank account validation completed successfully via NPCI.',
        ),
      ],
    );
  }

  Widget _buildUpdateTile({
    required IconData icon,
    required String title,
    required String time,
    required String desc,
    Color iconColor = _primaryRed,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor == _primaryRed ? _softPink : Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 10,
                        color: _textLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    color: _textMid,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: _textLight, size: 16),
        ],
      ),
    );
  }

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
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor),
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
                  fontSize: 11, fontWeight: FontWeight.bold, color: _primaryRed)),
          const SizedBox(width: 2),
          const Icon(Icons.arrow_forward, size: 13, color: _primaryRed),
        ],
      ),
    );
  }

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
        selectedItemColor: _primaryRed,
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
