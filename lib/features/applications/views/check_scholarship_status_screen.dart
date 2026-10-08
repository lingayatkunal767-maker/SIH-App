import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/application_details_screen.dart';
import 'package:sih_app/features/home/views/home_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/core/services/push_notification_service.dart';
import 'package:sih_app/models/application.dart';

class CheckScholarshipStatusScreen extends StatefulWidget {
  const CheckScholarshipStatusScreen({super.key});

  @override
  State<CheckScholarshipStatusScreen> createState() => _CheckScholarshipStatusScreenState();
}

class _CheckScholarshipStatusScreenState extends State<CheckScholarshipStatusScreen> {
  ApplicationModel? _application;
  StreamSubscription? _statusSub;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _loadApplication();

    // 1. Listen for instant real-time admin action events
    _statusSub = PushNotificationService().onApplicationStatusChanged.listen((_) {
      if (mounted) _loadApplication();
    });

    // 2. High-reliability polling every 3 seconds to ensure sync with Web Dashboard
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) _loadApplication();
    });
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadApplication() async {
    try {
      final student = SupabaseService.currentStudent ?? await SupabaseService.fetchStudent();
      final apps = await SupabaseService.fetchApplications(studentId: student?.id);
      if (apps.isNotEmpty && mounted) {
        setState(() => _application = apps.first);
      }
    } catch (e) {
      debugPrint('Status screen load error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const themeBg = Color(0xFFFFF5F6);
    const primaryBrown = Color(0xFF7A3E48);
    const lightBeige = Color(0xFFFBF6F3);
    const mediumBeige = Color(0xFFF3E8DF);

    final statusStr = (_application?.status ?? '').toUpperCase();
    final isSanctioned = statusStr == 'SANCTIONED';
    final isDisbursed = statusStr == 'DISBURSED';
    final isApproved = statusStr == 'APPROVED';
    final isRejected = statusStr == 'REJECTED';
    final isDeficiency = statusStr.contains('DEFICIENCY');

    Color badgeBg = const Color(0xFFFDF0EC);
    Color badgeColor = primaryBrown;
    IconData badgeIcon = Icons.hourglass_bottom;
    String badgeText = l10n?.underVerificationBadge ?? 'UNDER VERIFICATION';

    if (isDisbursed) {
      badgeBg = const Color(0xFFE8F5E9);
      badgeColor = const Color(0xFF2E7D32);
      badgeIcon = Icons.check_circle_outline;
      badgeText = 'DISBURSED (PAID)';
    } else if (isSanctioned || isApproved) {
      badgeBg = const Color(0xFFE8F5E9);
      badgeColor = const Color(0xFF2E7D32);
      badgeIcon = Icons.verified_outlined;
      badgeText = 'SANCTIONED & APPROVED';
    } else if (isRejected) {
      badgeBg = const Color(0xFFFFEBEE);
      badgeColor = const Color(0xFFC62828);
      badgeIcon = Icons.cancel_outlined;
      badgeText = 'NOT APPROVED / REJECTED';
    } else if (isDeficiency) {
      badgeBg = const Color(0xFFFFF3E0);
      badgeColor = const Color(0xFFE65100);
      badgeIcon = Icons.warning_amber_rounded;
      badgeText = 'DEFICIENCY RAISED';
    }

    String infoTitle = l10n?.alreadyHaveAppTitle ?? 'You already have a scholarship application in progress.';
    String infoDesc = l10n?.alreadyHaveAppDesc ?? 'A student can receive only one scholarship at a time under Ministry guidelines.';
    IconData infoIcon = Icons.info_outline;
    Color infoIconBg = primaryBrown;

    if (isDisbursed) {
      final amount = _application?.sanctionedAmount.toInt() ?? 20000;
      infoTitle = '🎉 Scholarship Disbursed: ₹$amount!';
      infoDesc = 'Direct Benefit Transfer (DBT) has been credited to your bank account via PFMS/APBS.';
      infoIcon = Icons.account_balance_wallet_outlined;
      infoIconBg = const Color(0xFF2E7D32);
    } else if (isSanctioned || isApproved) {
      final amount = _application?.sanctionedAmount.toInt() ?? 20000;
      infoTitle = '✅ Scholarship Sanctioned for ₹$amount!';
      infoDesc = 'Sanction order approved by District Welfare Officer (DTWO). Queued for DBT clearing.';
      infoIcon = Icons.verified;
      infoIconBg = const Color(0xFF2E7D32);
    } else if (isRejected) {
      infoTitle = '⚠️ Application Not Approved';
      infoDesc = 'Statutory verification was not cleared by District Welfare Officer. Please review exceptions or submit an appeal.';
      infoIcon = Icons.warning_amber_rounded;
      infoIconBg = const Color(0xFFC62828);
    }

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, color: Color(0xFF36151C)),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        l10n?.newApplicationTitle ?? 'New Application',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF36151C),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _loadApplication,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFE6DD),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.refresh, color: Color(0xFF4E342E), size: 20),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: RefreshIndicator(
                color: primaryBrown,
                onRefresh: _loadApplication,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      // Back to applications link
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Row(
                          children: [
                            const Icon(Icons.arrow_back, size: 14, color: Color(0xFF7A3E48)),
                            const SizedBox(width: 4),
                            Text(
                              l10n?.backToApplications ?? 'Back to Applications',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF7A3E48),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title & Subtitle
                      Text(
                        l10n?.checkScholarshipStatus ?? 'Check Scholarship Status',
                        style: const TextStyle(
                          fontSize: 28,
                          fontFamily: 'Times New Roman',
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF36151C),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n?.verifyingActiveScholarships ?? 'Verifying active scholarships for Academic Year 2024–25.',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF4B2127),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // White Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(badgeIcon, size: 12, color: badgeColor),
                                      const SizedBox(width: 4),
                                      Text(
                                        badgeText,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: badgeColor,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text(
                                  'AY 2024–25',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF4B2127),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _application?.courseName ?? 'Post-Matric Scholarship for ST Students',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF36151C),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${l10n?.academicYearLabel ?? 'Academic Year'}: ${_application?.academicYear ?? 'AY 2024–25'}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF4B2127),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${l10n?.applicationIdLabel ?? 'Application ID'}: #${_application?.id ?? 'MOTA-2024-08172'}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF4B2127),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: lightBeige,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n?.currentStatusLabel ?? 'Current Status',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF36151C),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: badgeColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _application?.status ?? (l10n?.underVerificationStatus ?? 'Under Verification'),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: badgeColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Info Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: lightBeige,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: infoIconBg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(infoIcon, color: Colors.white, size: 20),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              infoTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF36151C),
                                height: 1.3,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              infoDesc,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF4B2127),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Buttons
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ApplicationDetailsScreen(application: _application),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBrown,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n?.viewApplicationBtn ?? 'View Application',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: mediumBeige,
                            foregroundColor: primaryBrown,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            l10n?.backBtn ?? 'Back',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, l10n),
    );
  }

  Widget _buildBottomNav(BuildContext context, AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5D5D8))),
      ),
      child: BottomNavigationBar(
        currentIndex: 1, // Applications tab
        onTap: (index) {
          if (index != 1) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => HomeScreen(initialIndex: index),
              ),
              (route) => false,
            );
          } else {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(initialIndex: 1),
              ),
              (route) => false,
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF7A3E48),
        unselectedItemColor: const Color(0xFF4B2127),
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
            icon: const Icon(Icons.fact_check_outlined),
            activeIcon: const Icon(Icons.fact_check),
            label: 'Applied', // Based on screenshot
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
