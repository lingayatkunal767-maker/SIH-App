import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/profile/views/profile_screen.dart';
import 'package:sih_app/features/applications/views/applications_screen.dart';
import 'package:sih_app/features/applications/views/new_application_screen.dart';
import 'package:sih_app/features/applications/views/check_scholarship_status_screen.dart';
import 'package:sih_app/features/documents/views/digivault_screen.dart';
import 'package:sih_app/features/profile/views/notifications_screen.dart';
import 'package:sih_app/features/payments/views/payments_screen.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';
import 'package:sih_app/features/eligibility/views/check_eligibility_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/core/services/push_notification_service.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/scholarship.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;

  static const Color _primaryRed = Color(0xFF4B2127);
  static const Color _bgColor = Color(0xFFFFF5F6);
  static const Color _cardBg = Colors.white;
  static const Color _softPink = Color(0xFFFBE9EB);
  static const Color _borderColor = Color(0xFFE5D5D8);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF4B2127);
  static const Color _textLight = Color(0xFF9E9E9E);
  static const Color _green = Color(0xFF2E7D32);
  static const Color _greenBg = Color(0xFFE8F5E9);
  
  static const double _kFabWidth = 142.0;
  static const double _kFabHeight = 50.0;
  
  Offset? _jagoPosition;
  bool _isDraggingJago = false;
  bool _hasAppliedForScholarship = false;
  StudentModel? _activeStudent;
  ApplicationModel? _activeApplication;
  List<ScholarshipModel> _dynamicSchemes = [];
  StreamSubscription? _statusSub;
  Timer? _homeRefreshTimer;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _loadDynamicHomeData();

    // 1. Listen for real-time admin processing notifications
    _statusSub = PushNotificationService().onApplicationStatusChanged.listen((_) {
      if (mounted) _loadDynamicHomeData();
    });

    // 2. Refresh dynamic status periodically to ensure sync with Web Dashboard
    _homeRefreshTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) _loadDynamicHomeData();
    });
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _homeRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadDynamicHomeData() async {
    try {
      final student = await SupabaseService.fetchStudent();
      final apps = await SupabaseService.fetchApplications(studentId: student?.id);
      final schemes = await SupabaseService.fetchSchemes();
      if (mounted) {
        setState(() {
          _activeStudent = student;
          
          final activeApp = apps.where((app) => app.academicYear == '2024-25').isEmpty 
              ? null 
              : apps.where((app) => app.academicYear == '2024-25').first;

          if (activeApp != null) {
            _activeApplication = activeApp;
            _hasAppliedForScholarship = true;
          } else {
            _activeApplication = null;
            _hasAppliedForScholarship = false;
          }

          if (schemes.isNotEmpty) {
            _dynamicSchemes = schemes;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading dynamic home data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenSize = MediaQuery.of(context).size;
    final double rightSnapX = screenSize.width - _kFabWidth - 18.0;
    final double defaultY = screenSize.height - kBottomNavigationBarHeight - 96.0;

    final currentPos = _jagoPosition ?? Offset(rightSnapX, defaultY);
    final clampedX = currentPos.dx.clamp(16.0, rightSnapX);
    final clampedY = currentPos.dy.clamp(
      kToolbarHeight + 10,
      screenSize.height - kBottomNavigationBarHeight - _kFabHeight - 20,
    );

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
            AnimatedPositioned(
              duration: _isDraggingJago ? Duration.zero : const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              left: clampedX,
              top: clampedY,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const JagoScreen()));
                },
                onPanStart: (_) => setState(() => _isDraggingJago = true),
                onPanUpdate: (details) {
                  setState(() {
                    final currentPos = _jagoPosition ?? Offset(rightSnapX, defaultY);
                    final newX = (currentPos.dx + details.delta.dx).clamp(16.0, rightSnapX);
                    final newY = (currentPos.dy + details.delta.dy).clamp(
                      kToolbarHeight + 10,
                      screenSize.height - kBottomNavigationBarHeight - _kFabHeight - 20,
                    );
                    _jagoPosition = Offset(newX, newY);
                  });
                },
                onPanEnd: (details) {
                  // Snap to left or right edge based on the final position
                  final targetX = (clampedX < screenSize.width / 2) ? 16.0 : rightSnapX;
                  final targetY = clampedY;
                  setState(() {
                    _isDraggingJago = false;
                    _jagoPosition = Offset(targetX, targetY);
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
    return AnimatedScale(
      scale: _isDraggingJago ? 1.05 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          width: _kFabWidth,
          height: _kFabHeight,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8C3848), Color(0xFF4A1821)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4A1821).withValues(alpha: 0.45),
                blurRadius: 14,
                spreadRadius: 1,
                offset: const Offset(0, 6),
              ),
              const BoxShadow(
                color: Color(0x26000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mic, color: Colors.white, size: 20),
              SizedBox(width: 6),
              Text(
                'JAGO',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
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
    return RefreshIndicator(
      color: _primaryRed,
      onRefresh: _loadDynamicHomeData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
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
                if (_hasAppliedForScholarship) ...[
                  _buildTrackingCard(l10n),
                  const SizedBox(height: 24),
                ],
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
                  trailing: _buildPill(
                    _dynamicSchemes.isNotEmpty
                        ? '${_dynamicSchemes.length} Schemes'
                        : (l10n?.schemesCount ?? '5 Schemes'),
                    _softPink,
                    _primaryRed,
                  ),
                  action: _buildTextAction(l10n?.viewAll ?? 'View All', () {}),
                ),
                const SizedBox(height: 12),
                _buildScholarshipCarousel(l10n),
                const SizedBox(height: 24),

                // Application Health
                if (_hasAppliedForScholarship) ...[
                  _buildHealthCard(l10n),
                  const SizedBox(height: 24),
                ],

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
            child: Center(
              child: Text(
                _activeStudent?.initials ?? 'RG',
                style: const TextStyle(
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
                Text(
                  _activeStudent?.fullName ?? 'Rahul Gavit',
                  style: const TextStyle(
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
                      _activeStudent?.isPvtg == true ? 'PVTG Tribal Scholar' : (l10n?.motaScholar ?? 'MoTA Scholar'),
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
            onLongPress: () {
              PushNotificationService().triggerDemoFloatingBanner();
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
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Card: Check Eligibility
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckEligibilityScreen()));
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.edit_square, color: _primaryRed, size: 20),
                  const SizedBox(height: 12),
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
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _textDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Check now',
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
          child: GestureDetector(
            onTap: () {
              if (_activeApplication != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CheckScholarshipStatusScreen()),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CheckScholarshipStatusScreen()),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _softPink,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: Builder(
                builder: (context) {
                  final statusUpper = (_activeApplication?.status ?? '').toUpperCase();
                  final isSanctioned = statusUpper == 'SANCTIONED';
                  final isDisbursed = statusUpper == 'DISBURSED';
                  final isRejected = statusUpper == 'REJECTED';
                  final amount = _activeApplication?.sanctionedAmount.toInt() ?? 20000;

                  Color pillBg = _cardBg;
                  Color pillColor = _primaryRed;
                  String pillText = _activeApplication != null ? _activeApplication!.status : 'Not Started';
                  String amountStr = _activeApplication != null && _activeApplication!.sanctionedAmount > 0
                      ? '₹${_activeApplication!.sanctionedAmount.toInt()}'
                      : 'Processing';

                  if (isDisbursed) {
                    pillBg = _greenBg;
                    pillColor = _green;
                    pillText = 'Disbursed';
                    amountStr = '₹$amount';
                  } else if (isSanctioned) {
                    pillBg = _greenBg;
                    pillColor = _green;
                    pillText = 'Sanctioned';
                    amountStr = '₹$amount';
                  } else if (isRejected) {
                    pillBg = const Color(0xFFFFEBEE);
                    pillColor = const Color(0xFFC62828);
                    pillText = 'Rejected';
                    amountStr = '₹0';
                  } else if (_activeApplication == null) {
                    pillText = 'NOT STARTED';
                    amountStr = '₹20,000';
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.currency_rupee, color: pillColor, size: 20),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: pillBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                pillText.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: pillColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                      Text(
                        amountStr,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: _textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _activeApplication?.courseName ?? 'Post-Matric AY 2024–25',
                        style: const TextStyle(
                          fontSize: 10,
                          color: _textMid,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _textDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _activeApplication != null ? 'View details' : 'Apply now',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    ),
    );
  }

  // ─── SCHOLARSHIP CAROUSEL ─────────────────────────────────────────────────

  Widget _buildScholarshipCarousel(AppLocalizations? l10n) {
    final List<_ScholarshipData> scholarships = _dynamicSchemes.isNotEmpty
        ? _dynamicSchemes.map((s) {
            return _ScholarshipData(
              title: s.name,
              subtitle: s.targetEducationLevel ?? s.description ?? 'ST Education Grant',
              badge: s.maxIncomeLimit != null
                  ? 'Limit < ₹${(s.maxIncomeLimit! / 100000).toStringAsFixed(1)}L'
                  : 'Merit Fellowship',
              badgeColor: _greenBg,
              badgeTextColor: _green,
              icon: Icons.school_outlined,
              actionText: l10n?.apply ?? 'Apply',
              onAction: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const NewApplicationScreen()));
              },
            );
          }).toList()
        : [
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
      height: 170,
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

  Widget _buildTrackingCard(AppLocalizations? l10n) {
    final appId = _activeApplication?.id ?? 'MOTA-24-08172';
    final schemeName = _activeApplication?.courseName ?? 'Post-Matric Scholarship';
    final status = _activeApplication?.status ?? 'Under Verification';
    final statusUpper = status.toUpperCase();
    final isSanctioned = statusUpper == 'SANCTIONED';
    final isDisbursed = statusUpper == 'DISBURSED';
    final isRejected = statusUpper == 'REJECTED';
    final rawStage = _activeApplication?.currentStage ?? 3;
    final effectiveStage = isDisbursed ? 5 : (isSanctioned ? 4 : (rawStage >= 5 ? 5 : rawStage));

    Color badgeBg = const Color(0xFFFDF0EC);
    Color badgeColor = _primaryRed;
    String badgeText = status;

    if (isDisbursed) {
      badgeBg = const Color(0xFFE8F5E9);
      badgeColor = const Color(0xFF2E7D32);
      badgeText = 'DISBURSED';
    } else if (isSanctioned) {
      badgeBg = const Color(0xFFE8F5E9);
      badgeColor = const Color(0xFF2E7D32);
      badgeText = 'SANCTIONED';
    } else if (isRejected) {
      badgeBg = const Color(0xFFFFEBEE);
      badgeColor = const Color(0xFFC62828);
      badgeText = 'REJECTED';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'APPLICATION #$appId',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: _textMid,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: badgeColor.withOpacity(0.3)),
                ),
                child: Text(
                  badgeText.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            schemeName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'serif',
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Stage $effectiveStage of 5 · Health Score ${_activeApplication?.healthScore ?? 90}%',
            style: const TextStyle(
              fontSize: 12,
              color: _textMid,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTrackerStep('Applied', effectiveStage >= 1 ? (effectiveStage == 1 ? 'active' : 'completed') : 'inactive', hasLeftLine: false, hasRightLine: true, isLeftCompleted: false, isRightCompleted: effectiveStage > 1),
              _buildTrackerStep('School\nverified', effectiveStage >= 2 ? (effectiveStage == 2 ? 'active' : 'completed') : 'inactive', hasLeftLine: true, hasRightLine: true, isLeftCompleted: effectiveStage > 1, isRightCompleted: effectiveStage > 2),
              _buildTrackerStep('District\nattested', effectiveStage >= 3 ? (effectiveStage == 3 ? 'active' : 'completed') : 'inactive', hasLeftLine: true, hasRightLine: true, isLeftCompleted: effectiveStage > 2, isRightCompleted: effectiveStage > 3),
              _buildTrackerStep('Sanction', effectiveStage >= 4 ? (effectiveStage == 4 && !isDisbursed ? 'active' : 'completed') : 'inactive', hasLeftLine: true, hasRightLine: true, isLeftCompleted: effectiveStage > 3, isRightCompleted: effectiveStage > 4),
              _buildTrackerStep('Paid', effectiveStage >= 5 ? 'completed' : 'inactive', hasLeftLine: true, hasRightLine: false, isLeftCompleted: effectiveStage >= 5, isRightCompleted: false),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: _borderColor),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckScholarshipStatusScreen()));
            },
            child: Text(
              l10n?.trackStatus ?? 'Track status',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _primaryRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackerStep(
    String label,
    String status, {
    required bool hasLeftLine,
    required bool hasRightLine,
    required bool isLeftCompleted,
    required bool isRightCompleted,
  }) {
    final isCompleted = status == 'completed';
    final isActive = status == 'active';

    Widget innerCircle;
    Color borderColor;

    if (isCompleted) {
      borderColor = _green;
      innerCircle = const Icon(Icons.check, size: 14, color: _green);
    } else if (isActive) {
      borderColor = _primaryRed;
      innerCircle = Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: _primaryRed,
          shape: BoxShape.circle,
        ),
      );
    } else {
      borderColor = _borderColor;
      innerCircle = Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: _borderColor,
          shape: BoxShape.circle,
        ),
      );
    }

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 2,
                  color: hasLeftLine ? (isLeftCompleted ? _green : _borderColor) : Colors.transparent,
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: borderColor,
                    width: isActive ? 2.5 : 1.5,
                  ),
                  color: Colors.white,
                ),
                child: Center(child: innerCircle),
              ),
              Expanded(
                child: Container(
                  height: 2,
                  color: hasRightLine ? (isRightCompleted ? _green : _borderColor) : Colors.transparent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? _primaryRed : (isCompleted ? _textDark : _textMid),
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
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
                color: _textDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                s.actionText,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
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
          icon: Icons.access_time,
          title: l10n?.trackStatus ?? 'Track Status',
          subtitle: l10n?.checkYourApplication ?? 'Check your application',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckScholarshipStatusScreen()));
          },
        ),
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
