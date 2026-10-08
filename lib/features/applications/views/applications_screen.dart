import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/new_application_screen.dart';
import 'package:sih_app/features/applications/views/application_details_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/core/services/push_notification_service.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/core/widgets/user_avatar.dart';

class ApplicationsScreen extends StatefulWidget {
  final Function(int) onNavigate;

  const ApplicationsScreen({super.key, required this.onNavigate});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  static const Color _themeBg = Color(0xFFFFF5F6);
  static const Color _primaryBrown = Color(0xFF4B2127);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF4B2127);
  static const Color _softPeach = Color(0xFFF3E8DF);
  static const Color _borderColor = Color(0xFFE5D5D8);

  StudentModel? _student;
  List<ApplicationModel> _applications = [];
  bool _isLoading = true;
  StreamSubscription? _statusSub;
  Timer? _pollTimer;

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void initState() {
    super.initState();
    _loadApplications();

    // 1. Listen for real-time status update events
    _statusSub = PushNotificationService().onApplicationStatusChanged.listen((_) {
      if (mounted) _loadApplications();
    });

    // 2. High-reliability polling every 3 seconds while on screen
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) _loadApplications();
    });
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadApplications() async {
    try {
      final student = await SupabaseService.fetchStudent();
      final apps = await SupabaseService.fetchApplications(studentId: student?.id);
      if (mounted) {
        setState(() {
          _student = student;
          _applications = apps;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading applications: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Today';
    return '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeApps = _applications.where((a) => a.academicYear == '2024-25').toList();
    final historyApps = _applications.where((a) => a.academicYear != '2024-25').toList();

    return Scaffold(
      backgroundColor: _themeBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: _primaryBrown,
          onRefresh: _loadApplications,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Custom App Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _softPeach,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.account_balance, color: _primaryBrown, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: _textMid,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              l10n?.applicationsTitle ?? 'Applications',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _textDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.notifications_none, color: _primaryBrown),
                        const SizedBox(width: 16),
                        UserAvatar(
                          name: _student?.fullName ?? 'Student',
                          size: 34,
                          borderColor: _borderColor,
                          borderWidth: 1.5,
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 32),

                // Header Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.applicationsTitle ?? 'Applications',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n?.trackManageScholarships ?? 'Track & manage your scholarships',
                          style: const TextStyle(
                            fontSize: 13,
                            color: _textMid,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: _borderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.search, color: _textMid),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // New Application Button
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const NewApplicationScreen()),
                          );
                          _loadApplications();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryBrown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l10n?.newApplication ?? 'New Application',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n?.startApplyingForNew ?? 'Start applying for a new scholarship scheme',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _textMid,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // My Applications Section Header
                Row(
                  children: [
                    Text(
                      l10n?.myApplications ?? 'My Applications',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _softPeach,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${activeApps.length} Active',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _primaryBrown,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Live Synced',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Applications List
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: CircularProgressIndicator(color: _primaryBrown),
                    ),
                  )
                else if (activeApps.isEmpty)
                  _buildEmptyState(context, l10n)
                else
                  ...activeApps.map((app) => _buildApplicationCard(context, app, l10n)),

                const SizedBox(height: 32),
                
                // Scholarship History Section
                Row(
                  children: [
                    const Text(
                      'Scholarship History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${historyApps.length} Completed',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (historyApps.isEmpty)
                  const Text(
                    'No historical applications found.',
                    style: TextStyle(color: _textMid, fontSize: 13),
                  )
                else
                  ...historyApps.map((app) => _buildApplicationCard(context, app, l10n)),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations? l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: _softPeach,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.folder_open, color: _primaryBrown, size: 36),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Active Applications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You have not submitted any scholarship application yet. Tap "New Application" above to begin your scholarship application process.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: _textMid,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, ApplicationModel app, AppLocalizations? l10n) {
    final statusLower = app.status.toLowerCase();
    Color statusBg = _softPeach;
    Color statusColor = _primaryBrown;

    if (statusLower == 'disbursed') {
      statusBg = const Color(0xFFE8F5E9);
      statusColor = const Color(0xFF2E7D32);
    } else if (statusLower == 'sanctioned') {
      statusBg = const Color(0xFFFFF3E0);
      statusColor = const Color(0xFFE65100);
    } else if (statusLower.contains('exception') || statusLower == 'rejected') {
      statusBg = const Color(0xFFFFEBEE);
      statusColor = const Color(0xFFC62828);
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.courseName ?? 'Post-Matric Scholarship',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${app.academicYear ?? "AY 2024–25"} • MoTA Scheme',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _textMid,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  app.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Stepper
          _buildAppStepper(app, l10n),
          const SizedBox(height: 24),

          // Details Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFCF4F0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.applicationId ?? 'Application ID',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _textMid,
                      ),
                    ),
                    Text(
                      app.id,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.submittedOn ?? 'Submitted on',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _textMid,
                      ),
                    ),
                    Text(
                      _formatDate(app.submittedAt),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                  ],
                ),
                if (app.sanctionedAmount > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sanctioned Amount',
                        style: TextStyle(
                          fontSize: 12,
                          color: _textMid,
                        ),
                      ),
                      Text(
                        '₹${app.sanctionedAmount.toInt()}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // View Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ApplicationDetailsScreen(applicationId: app.id),
                  ),
                );
                _loadApplications();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryBrown,
                side: const BorderSide(color: _primaryBrown, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n?.viewApplicationDetails ?? 'View Application Details',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppStepper(ApplicationModel app, AppLocalizations? l10n) {
    final status = app.status.toLowerCase();
    final stage = app.currentStage;

    StepState subState = StepState.completed;
    StepState verState = StepState.current;
    StepState sancState = StepState.pending;
    StepState payState = StepState.pending;

    if (status == 'disbursed' || stage >= 7) {
      subState = StepState.completed;
      verState = StepState.completed;
      sancState = StepState.completed;
      payState = StepState.completed;
    } else if (status == 'sanctioned' || stage >= 5) {
      subState = StepState.completed;
      verState = StepState.completed;
      sancState = StepState.completed;
      payState = StepState.current;
    } else if (stage >= 2) {
      subState = StepState.completed;
      verState = StepState.current;
      sancState = StepState.pending;
      payState = StepState.pending;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStep(l10n?.stepSubmitted ?? 'Submitted', state: subState, isFirst: true),
        Expanded(child: _buildLine(subState == StepState.completed && verState != StepState.pending)),
        _buildStep(l10n?.stepVerification ?? 'Verification', state: verState),
        Expanded(child: _buildLine(verState == StepState.completed && sancState != StepState.pending)),
        _buildStep(l10n?.stepSanction ?? 'Sanction', state: sancState),
        Expanded(child: _buildLine(sancState == StepState.completed && payState != StepState.pending)),
        _buildStep(l10n?.stepPayment ?? 'Payment', state: payState, isLast: true),
      ],
    );
  }

  Widget _buildLine(bool isCompleted) {
    return Container(
      height: 2,
      margin: const EdgeInsets.only(top: 12),
      color: isCompleted ? _primaryBrown : _borderColor,
    );
  }

  Widget _buildStep(String label, {required StepState state, bool isFirst = false, bool isLast = false}) {
    Widget circle;
    if (state == StepState.completed) {
      circle = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: Color(0xFF378759),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 16, color: Colors.white),
      );
    } else if (state == StepState.current) {
      circle = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: _primaryBrown,
          shape: BoxShape.circle,
          border: Border.all(color: _softPeach, width: 4),
        ),
      );
    } else {
      circle = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: _borderColor, width: 2),
        ),
        child: Center(
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: _borderColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        circle,
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: state != StepState.pending ? FontWeight.w700 : FontWeight.w500,
            color: state != StepState.pending ? _primaryBrown : _textMid,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav(AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _borderColor)),
      ),
      child: BottomNavigationBar(
        currentIndex: 1,
        onTap: widget.onNavigate,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: _primaryBrown,
        unselectedItemColor: _textMid,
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
            label: l10n?.navApplications ?? 'Applied',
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

enum StepState {
  completed,
  current,
  pending
}
