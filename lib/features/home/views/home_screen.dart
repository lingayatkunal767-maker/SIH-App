import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/profile/views/profile_screen.dart';

import 'package:sih_app/features/applications/views/applications_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    // We handle rendering different screens within the Scaffold for Home, Applications, etc.
    // However, ApplicationsScreen has its own Scaffold and Appbar/BottomNav in our implementation.
    // Let's just return the ApplicationsScreen directly if index == 1 to keep its custom UI.
    if (_selectedIndex == 1) {
      return ApplicationsScreen(
        onNavigate: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F4),
      body: SafeArea(
        child: _buildBody(l10n),
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    );
  }

  Widget _buildBody(AppLocalizations? l10n) {
    if (_selectedIndex == 4) {
      return const ProfileScreen();
    }
    
    // Default Home Tab
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAppBar(l10n),
            const SizedBox(height: 24),
            _buildTopSection(l10n),
            const SizedBox(height: 20),
            _buildStatusCards(l10n),
            const SizedBox(height: 32),
            _buildAvailableScholarships(l10n),
            const SizedBox(height: 32),
            _buildApplicationHealth(l10n),
            const SizedBox(height: 32),
            _buildQuickActions(l10n),
            const SizedBox(height: 32),
            _buildLatestUpdates(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(AppLocalizations? l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF6D4C41),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_outline, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rahul Gavit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212121),
                  ),
                ),
                Text(
                  l10n?.motaScholar ?? 'MoTA Scholar',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ],
        ),
        Stack(
          children: [
            const Icon(Icons.notifications_none, size: 28, color: Color(0xFF424242)),
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFBF8F4), width: 2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTopSection(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.academicYear ?? 'ACADEMIC YEAR 2024-25',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: Color(0xFF757575),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n?.scholarPortal ?? 'Scholar Portal',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(0xFF212121),
            fontFamily: 'serif', // matching the serif font in the image
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCards(AppLocalizations? l10n) {
    return Row(
      children: [
        Expanded(
          child: _buildStatusCard(
            l10n?.activeStatus ?? 'Active',
            '1',
            Icons.folder_outlined,
            l10n?.detailsLink ?? 'Details',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatusCard(
            l10n?.inProcessStatus ?? 'In Process',
            '2',
            Icons.access_time,
            l10n?.detailsLink ?? 'Details',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatusCard(
            l10n?.sanctionedStatus ?? 'Sanctioned',
            '${l10n?.rupeeSymbol ?? '₹'}0',
            Icons.currency_rupee,
            l10n?.detailsLink ?? 'Details',
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(String title, String value, IconData icon, String detailsText) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF6D4C41)),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF616161),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableScholarships(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n?.availableScholarships ?? 'Available Scholarships',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF212121),
                      ),
                    ),
                  ),
              ],
            ),
            ),
            Row(
              children: [
                Text(
                  l10n?.viewAll ?? 'View All',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4C41),
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 14, color: Color(0xFF6D4C41)),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              _buildScholarshipCard(
                l10n?.preMatricScholarship ?? 'Pre-Matric Scholarship',
                l10n?.class9and10 ?? 'Class 9 & 10',
                l10n?.potentiallyEligible ?? 'Potentially Eligible',
                Icons.school_outlined,
                l10n?.apply ?? 'Apply',
              ),
              const SizedBox(width: 16),
              _buildScholarshipCard(
                l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                l10n?.class11and12 ?? 'Class 11, 12 & Degree',
                l10n?.underVerification ?? 'Under Verification',
                Icons.fact_check_outlined,
                l10n?.track ?? 'Track',
              ),
              const SizedBox(width: 16),
              _buildScholarshipCard(
                l10n?.topClassScholarship ?? 'Top Class',
                l10n?.higherEducation ?? 'Higher Education',
                l10n?.potentiallyEligible ?? 'Potentially Eligible',
                Icons.account_balance_outlined,
                l10n?.apply ?? 'Apply',
              ),
              const SizedBox(width: 16),
              _buildScholarshipCard(
                l10n?.nfstScholarship ?? 'National Fellowship (NFST)',
                l10n?.researchScholars ?? 'Research Scholars',
                l10n?.potentiallyEligible ?? 'Potentially Eligible',
                Icons.science_outlined,
                l10n?.apply ?? 'Apply',
              ),
              const SizedBox(width: 16),
              _buildScholarshipCard(
                l10n?.nosScholarship ?? 'National Overseas Scholarship (NOS)',
                l10n?.studyAbroad ?? 'Study Abroad',
                l10n?.potentiallyEligible ?? 'Potentially Eligible',
                Icons.flight_takeoff,
                l10n?.apply ?? 'Apply',
              ),
            ],
          ),
          ),
        ),
      ],
    );
  }

  Widget _buildScholarshipCard(String title, String subtitle, String badge, IconData icon, String actionText) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFF3E8DF),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: const Color(0xFF6D4C41)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8DF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4C41),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF757575),
            ),
          ),
          const Spacer(),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                actionText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6D4C41),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward, size: 14, color: Color(0xFF6D4C41)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationHealth(AppLocalizations? l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.health_and_safety_outlined, color: Color(0xFF6D4C41), size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n?.applicationHealth ?? 'Application Health',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF212121),
                        ),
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n?.actionItemsCount ?? '2 Action Items',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4C41),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n?.healthIssueDesc ?? 'Awaiting updated FY 24-25 income certificate & Bank NPCI seeding check.',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF616161),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                l10n?.resolveIssues ?? 'Resolve Issues',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6D4C41),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward, size: 14, color: Color(0xFF6D4C41)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                l10n?.quickActions ?? 'Quick Actions',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF212121),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n?.directServices ?? 'Direct Services',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF757575),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildActionTile(
          Icons.edit_document,
          l10n?.applyForScholarship ?? 'Apply for Scholarship',
          l10n?.startNewApplication ?? 'Start a new application',
          trailingIcon: Icons.arrow_forward,
        ),
        const SizedBox(height: 12),
        _buildActionTile(
          Icons.mic_none,
          l10n?.jago ?? 'JAGO',
          l10n?.jagoDesc ?? 'Personalized scholarship guidance',
          trailingIcon: Icons.graphic_eq,
        ),
        const SizedBox(height: 12),
        _buildActionTile(
          Icons.explore_outlined,
          l10n?.trackStatus ?? 'Track Status',
          l10n?.checkYourApplication ?? 'Check your application',
          trailingIcon: Icons.arrow_forward,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n?.notSureWhichScheme ?? 'Not sure which scheme fits?',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF757575),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8DF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tune, size: 14, color: Color(0xFF6D4C41)),
                  const SizedBox(width: 4),
                  Text(
                    l10n?.checkEligibility ?? 'Check Eligibility',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6D4C41),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionTile(IconData icon, String title, String subtitle, {IconData? trailingIcon}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFF3E8DF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF6D4C41)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212121),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          if (trailingIcon != null)
            Icon(trailingIcon, size: 20, color: const Color(0xFF424242)),
        ],
      ),
    );
  }

  Widget _buildLatestUpdates(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                l10n?.latestUpdates ?? 'Latest Updates',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF212121),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n?.markAllRead ?? 'Mark all read',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6D4C41),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: Column(
            children: [
              _buildUpdateItem(
                Icons.attach_file,
                l10n?.uploadRequiredDoc ?? 'Upload Required Document',
                l10n?.twoHoursAgo ?? '2h ago',
                l10n?.uploadDocDesc ?? 'Income certificate pending verification by District Officer.',
              ),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              _buildUpdateItem(
                Icons.check_circle_outline,
                l10n?.applicationVerified ?? 'Application Verified',
                l10n?.yesterday ?? 'Yesterday',
                l10n?.appVerifiedDesc ?? 'Post-Matric application verified by Govt. Tribal High School, Nandurbar.',
                iconColor: Colors.green,
                iconBgColor: Colors.green.withOpacity(0.1),
              ),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              _buildUpdateItem(
                Icons.account_balance,
                l10n?.dbtPaymentUpdate ?? 'DBT Payment Update',
                l10n?.threeDaysAgo ?? '3 days ago',
                l10n?.dbtPaymentDesc ?? 'Aadhaar-seeded bank account validation completed successfully via NPCI.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateItem(IconData icon, String title, String time, String desc, {Color? iconColor, Color? iconBgColor}) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor ?? const Color(0xFFF3E8DF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: iconColor ?? const Color(0xFF6D4C41)),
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
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF212121),
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9E9E9E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757575),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(top: 12.0),
            child: Icon(Icons.chevron_right, size: 20, color: Color(0xFFBDBDBD)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF6D4C41),
        unselectedItemColor: const Color(0xFF9E9E9E),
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
