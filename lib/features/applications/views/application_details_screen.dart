import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/document_checking_screen.dart';
import 'package:sih_app/features/home/views/home_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/core/services/push_notification_service.dart';
import 'package:sih_app/models/application.dart';

class ApplicationDetailsScreen extends StatefulWidget {
  final ApplicationModel? application;
  final String? applicationId;
  const ApplicationDetailsScreen({
    super.key,
    this.application,
    this.applicationId,
  });

  @override
  State<ApplicationDetailsScreen> createState() => _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState extends State<ApplicationDetailsScreen> {
  ApplicationModel? _application;
  Map<String, dynamic>? _latestDeficiency;
  StreamSubscription? _statusSub;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _application = widget.application;
    _fetchDetails();

    // 1. Real-time admin action event listener
    _statusSub = PushNotificationService().onApplicationStatusChanged.listen((_) {
      if (mounted) _fetchDetails();
    });

    // 2. Continuous 3-second poller to guarantee synchronization with Web Dashboard
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) _fetchDetails();
    });
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchDetails() async {
    try {
      final student = SupabaseService.currentStudent ?? await SupabaseService.fetchStudent();
      final apps = await SupabaseService.fetchApplications(studentId: student?.id);
      if (apps.isNotEmpty && mounted) {
        setState(() {
          final targetId = widget.applicationId ?? _application?.id ?? widget.application?.id;
          if (targetId != null) {
            _application = apps.firstWhere((a) => a.id == targetId, orElse: () => apps.first);
          } else {
            _application = apps.first;
          }
        });
      }

      final appId = _application?.id ?? 'MOTA-2024-08172';
      final defs = await SupabaseService.client
          .from('deficiencies')
          .select()
          .eq('application_id', appId)
          .order('created_at', ascending: false)
          .limit(1);

      if (mounted) {
        setState(() {
          if (defs.isNotEmpty) {
            _latestDeficiency = defs.first;
          } else {
            _latestDeficiency = null;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading application details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF4B2127);
    final greenColor = const Color(0xFF2E8B57);

    final statusStr = (_application?.status ?? '').toUpperCase();
    final isSanctioned = statusStr == 'SANCTIONED';
    final isDisbursed = statusStr == 'DISBURSED';
    final isApproved = statusStr == 'APPROVED';
    final isRejected = statusStr == 'REJECTED';
    final isCompletedOrCleared = isSanctioned || isDisbursed || isApproved;
    final hasDeficiency = !isCompletedOrCleared && _latestDeficiency != null && 
        (_latestDeficiency!['status']?.toString().toLowerCase() == 'pending');
    final effectiveStage = isDisbursed ? 7 : (isSanctioned ? 5 : (_application?.currentStage ?? (hasDeficiency ? 3 : 4)));

    Color badgeBg = const Color(0xFFFBE9EB);
    Color badgeColor = primaryBrown;
    String badgeText = (_application?.status ?? 'DOCUMENT CHECKING').toUpperCase();

    if (isDisbursed) {
      badgeBg = const Color(0xFFE8F5E9);
      badgeColor = const Color(0xFF2E7D32);
      badgeText = 'DISBURSED (PAID)';
    } else if (isSanctioned || isApproved) {
      badgeBg = const Color(0xFFE8F5E9);
      badgeColor = const Color(0xFF2E7D32);
      badgeText = 'SANCTIONED & APPROVED';
    } else if (isRejected) {
      badgeBg = const Color(0xFFFFEBEE);
      badgeColor = const Color(0xFFC62828);
      badgeText = 'NOT APPROVED / REJECTED';
    } else if (hasDeficiency) {
      badgeBg = const Color(0xFFFFF3E0);
      badgeColor = const Color(0xFFE65100);
      badgeText = 'ACTION REQUIRED: DEFICIENCY';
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
                        l10n?.applicationDetailsTitle ?? 'Application Details',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF36151C),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _fetchDetails,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFE6DD),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.refresh, color: Color(0xFF4B2127), size: 20),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                color: primaryBrown,
                onRefresh: _fetchDetails,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        // Top Card
                        Container(
                          padding: const EdgeInsets.all(16),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n?.schemeLabel ?? 'SCHEME',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF4B2127),
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _application?.courseName ?? (l10n?.postMatricScholarship ?? 'Post-Matric Scholarship'),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF36151C),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFBE9EB),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.account_balance, color: Color(0xFF4B2127), size: 20),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Flexible(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: RichText(
                                            overflow: TextOverflow.ellipsis,
                                            text: TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: '${l10n?.idLabel ?? 'ID'} ',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF4B2127),
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: '${_application?.id ?? 'MOTA-2024-08172'} ',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF36151C),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.copy, size: 14, color: Color(0xFF4B2127)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: badgeBg,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: badgeColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          badgeText,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: badgeColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Application Progress Card
                        _buildWhiteCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n?.applicationProgress ?? 'Application Progress',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF36151C),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF5F6),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'STEP $effectiveStage OF 7',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF4B2127),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n?.whereIsMyApplication ?? 'Where is my application?',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF4B2127),
                                ),
                              ),
                              const SizedBox(height: 24),
                              
                              // Timeline
                              _buildTimelineStep(
                                isFirst: true,
                                isCompleted: effectiveStage >= 1,
                                title: l10n?.statusSubmitted ?? 'Submitted',
                                color: greenColor,
                              ),
                              _buildTimelineStep(
                                isCompleted: effectiveStage >= 2,
                                title: l10n?.statusInstituteCheck ?? 'Institute Check',
                                color: greenColor,
                              ),
                              _buildTimelineStep(
                                isCurrent: effectiveStage == 3,
                                isCompleted: effectiveStage > 3,
                                isPending: effectiveStage < 3,
                                title: l10n?.statusDocumentCheck ?? 'Document Check',
                                subtitle: effectiveStage == 3
                                    ? (hasDeficiency
                                        ? 'Action required on ${_latestDeficiency!['document_type'] ?? 'documents'}'
                                        : (l10n?.checkingYourDocuments ?? 'Checking your documents'))
                                    : null,
                                color: effectiveStage > 3 ? greenColor : primaryBrown,
                              ),
                              _buildTimelineStep(
                                isCurrent: effectiveStage == 4,
                                isCompleted: effectiveStage > 4,
                                isPending: effectiveStage < 4,
                                title: l10n?.statusFinalCheck ?? 'Final Check',
                                color: effectiveStage > 4 ? greenColor : primaryBrown,
                              ),
                              _buildTimelineStep(
                                isCurrent: effectiveStage == 5,
                                isCompleted: effectiveStage > 5,
                                isPending: effectiveStage < 5,
                                title: l10n?.statusApproved ?? 'Approved',
                                color: effectiveStage > 5 ? greenColor : primaryBrown,
                              ),
                              _buildTimelineStep(
                                isCurrent: effectiveStage == 6,
                                isCompleted: effectiveStage > 6,
                                isPending: effectiveStage < 6,
                                title: l10n?.statusDbtMandate ?? 'DBT Mandate',
                                color: effectiveStage > 6 ? greenColor : primaryBrown,
                              ),
                              _buildTimelineStep(
                                isLast: true,
                                isCurrent: effectiveStage == 7,
                                isCompleted: effectiveStage >= 7,
                                isPending: effectiveStage < 7,
                                title: l10n?.statusPaid ?? 'Paid',
                                color: effectiveStage >= 7 ? greenColor : primaryBrown,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Application Health Card
                        _buildHealthCard(
                          l10n,
                          primaryBrown,
                          greenColor,
                          hasDeficiency: hasDeficiency,
                          isCompleted: isCompletedOrCleared,
                        ),
                        const SizedBox(height: 16),

                        // Action Needed Card
                        _buildActionNeededCard(
                          l10n,
                          primaryBrown,
                          greenColor,
                          hasDeficiency: hasDeficiency,
                          isSanctioned: isSanctioned || isApproved,
                          isDisbursed: isDisbursed,
                          isRejected: isRejected,
                        ),
                        const SizedBox(height: 16),

                        // Documents and Payment Lists
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DocumentCheckingScreen(
                                  documentName: _latestDeficiency?['document_type'],
                                  applicationRef: _application?.id,
                                ),
                              ),
                            );
                          },
                          child: _buildWhiteCard(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF5F6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.description_outlined, color: Color(0xFF4B2127), size: 20),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n?.healthDocuments ?? 'Documents',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF36151C),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        hasDeficiency
                                            ? '4 ready · 1 requires action'
                                            : 'All documents verified & active',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF4B2127),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: Color(0xFF4B2127)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildWhiteCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF5F6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.currency_rupee, color: Color(0xFF4B2127), size: 20),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n?.paymentTitle ?? 'Payment',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF36151C),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _application?.status == 'Sanctioned' || _application?.status == 'Disbursed'
                                          ? 'Direct DBT Sanctioned (₹20,000)'
                                          : (l10n?.notPaidYet ?? 'Not paid yet'),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: _application?.status == 'Sanctioned' || _application?.status == 'Disbursed'
                                            ? greenColor
                                            : const Color(0xFF4B2127),
                                        fontWeight: _application?.status == 'Sanctioned' || _application?.status == 'Disbursed'
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: Color(0xFF4B2127)),
                            ],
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

  Widget _buildHealthCard(
    AppLocalizations? l10n,
    Color primaryBrown,
    Color greenColor, {
    required bool hasDeficiency,
    required bool isCompleted,
  }) {
    final progress = hasDeficiency ? 0.8 : 1.0;
    final scoreText = hasDeficiency ? '4 / 5' : '5 / 5';
    final statusText = hasDeficiency ? (l10n?.healthReady ?? 'READY') : 'VERIFIED';

    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.applicationHealthTitle ?? 'Application Health',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF36151C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n?.isEverythingReady ?? 'Is everything ready?',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF4B2127),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: primaryBrown,
                      valueColor: AlwaysStoppedAnimation<Color>(greenColor),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            scoreText,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF36151C),
                            ),
                          ),
                          Text(
                            statusText,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4B2127),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHealthItem(l10n?.healthPersonal ?? 'Personal', true, greenColor),
                    const SizedBox(height: 8),
                    _buildHealthItem(l10n?.healthStStatus ?? 'ST Status', true, greenColor),
                    const SizedBox(height: 8),
                    _buildHealthItem(l10n?.healthEducation ?? 'Education', true, greenColor),
                    const SizedBox(height: 8),
                    _buildHealthItem(l10n?.healthInstitution ?? 'Institution', true, greenColor),
                    const SizedBox(height: 8),
                    _buildHealthItem(
                      l10n?.healthDocuments ?? 'Documents',
                      !hasDeficiency,
                      hasDeficiency ? primaryBrown : greenColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionNeededCard(
    AppLocalizations? l10n,
    Color primaryBrown,
    Color greenColor, {
    required bool hasDeficiency,
    required bool isSanctioned,
    bool isDisbursed = false,
    bool isRejected = false,
  }) {
    if (isRejected) {
      return _buildWhiteCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.cancel_outlined, color: Color(0xFFC62828), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Application Not Approved',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFC62828),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Application was not approved during statutory verification. You may review exceptions or file an appeal.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B2127),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isDisbursed) {
      return _buildWhiteCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.account_balance_wallet, color: Color(0xFF2E7D32), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DBT Grant Disbursed',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Scholarship grant of ₹${_application?.sanctionedAmount.toInt() ?? 20000} has been credited to your bank account via APBS.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B2127),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (!hasDeficiency) {
      return _buildWhiteCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.check_circle_outline, color: greenColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSanctioned ? 'Sanction Approved' : 'No Action Needed',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF36151C),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isSanctioned
                        ? 'Scholarship sanctioned for ₹${_application?.sanctionedAmount.toInt() ?? 20000}. Ready for DBT payment transfer.'
                        : 'All documents verified. Application progressing smoothly.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B2127),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final docType = _latestDeficiency!['document_type'] ?? (l10n?.incomeCertificate ?? 'Income Certificate');
    final reason = _latestDeficiency!['rejection_reason'] ?? (l10n?.needsCorrection ?? 'Needs correction');

    return _buildWhiteCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n?.actionNeededTitle ?? 'Action Needed',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF36151C),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: primaryBrown,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    '1',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(
            l10n?.whatDoINeedToFix ?? 'What do I need to fix?',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF4B2127),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: primaryBrown, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    docType,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF36151C),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reason,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF4B2127),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DocumentCheckingScreen(
                      documentName: docType,
                      applicationRef: _application?.id,
                    ),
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
              icon: const Icon(Icons.build_outlined, size: 16),
              label: Text(
                'Fix $docType',
                style: const TextStyle(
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

  Widget _buildWhiteCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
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
      child: child,
    );
  }

  Widget _buildTimelineStep({
    required String title,
    String? subtitle,
    Color? color,
    bool isFirst = false,
    bool isLast = false,
    bool isCompleted = false,
    bool isCurrent = false,
    bool isPending = false,
  }) {
    final defaultColor = const Color(0xFFE5D5D8);
    final dotColor = color ?? (isPending ? const Color(0xFFFBE9EB) : defaultColor);
    final lineColor = isCompleted ? color ?? defaultColor : defaultColor;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            // Top line
            Container(
              width: 2,
              height: 12,
              color: isFirst ? Colors.transparent : (isCompleted || isCurrent ? lineColor : defaultColor),
            ),
            // Dot
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isCompleted ? Colors.white : (isCurrent ? dotColor : dotColor),
                shape: BoxShape.circle,
                border: isCompleted ? Border.all(color: dotColor, width: 2) : null,
              ),
              child: isCompleted
                  ? Icon(Icons.check, size: 12, color: dotColor)
                  : (isCurrent
                      ? Center(
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : Center(
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFFBCAAA4),
                              shape: BoxShape.circle,
                            ),
                          ),
                        )),
            ),
            // Bottom line
            Container(
              width: 2,
              height: isLast ? 0 : (subtitle != null ? 36 : 24),
              color: isCompleted ? lineColor : defaultColor,
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: isFirst ? 14 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isCurrent || isCompleted ? FontWeight.w700 : FontWeight.w500,
                    color: isCurrent || isCompleted ? const Color(0xFF36151C) : const Color(0xFF4B2127),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4B2127),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHealthItem(String title, bool isReady, Color color) {
    return Row(
      children: [
        Icon(
          isReady ? Icons.check_circle : Icons.warning,
          color: color,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isReady ? FontWeight.w600 : FontWeight.w700,
              color: isReady ? const Color(0xFF36151C) : color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context, AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5D5D8))),
      ),
      child: SafeArea(
        top: false,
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
          selectedItemColor: const Color(0xFF4B2127),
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
              icon: const Icon(Icons.description_outlined),
              activeIcon: const Icon(Icons.description),
              label: 'APPLICATIONS', // Uses the styling from screenshot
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
      ),
    );
  }
}
