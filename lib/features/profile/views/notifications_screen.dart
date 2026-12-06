import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/core/services/push_notification_service.dart';
import 'package:sih_app/models/notification.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/check_scholarship_status_screen.dart';
import 'package:sih_app/features/documents/views/digivault_screen.dart';
import 'package:sih_app/features/payments/views/receipt_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotificationModel> _notifications = [];
  bool _isLoading = true;
  StreamSubscription<List<AppNotificationModel>>? _realtimeSubscription;
  StreamSubscription<AppNotificationModel>? _fcmSubscription;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _subscribeRealtime();

    // Listen for incoming foreground push alerts in real-time
    _fcmSubscription = PushNotificationService().onForegroundNotification.listen((newNotif) {
      if (mounted) {
        setState(() {
          _notifications.removeWhere((n) => n.id == newNotif.id);
          _notifications.insert(0, newNotif);
        });
      }
    });
  }

  void _subscribeRealtime() {
    try {
      _realtimeSubscription = SupabaseService.streamNotifications().listen((liveList) {
        if (mounted && liveList.isNotEmpty) {
          setState(() {
            _notifications = liveList;
            _isLoading = false;
          });
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _realtimeSubscription?.cancel();
    _fcmSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final fetched = await SupabaseService.fetchNotifications();
      if (mounted) {
        setState(() {
          if (fetched.isNotEmpty) {
            _notifications = fetched;
          } else {
            _notifications = _getFallbackNotifications();
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _notifications = _getFallbackNotifications();
          _isLoading = false;
        });
      }
    }
  }

  List<AppNotificationModel> _getFallbackNotifications() {
    return [
      AppNotificationModel(
        id: 'fallback-1',
        studentId: 'demo-student',
        title: 'Action Required: Income Certificate',
        message: 'DTWO Nandurbar has requested an updated income certificate for FY 2024-25.',
        type: 'alert',
        actionType: 'upload_document',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotificationModel(
        id: 'fallback-2',
        studentId: 'demo-student',
        title: 'Aadhaar Seeded & Active for DBT',
        message: 'Your State Bank of India account is successfully seeded with NPCI for DBT direct release.',
        type: 'success',
        actionType: 'view_payment',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AppNotificationModel(
        id: 'fallback-3',
        studentId: 'demo-student',
        title: 'Application Stage 3: Verification in Progress',
        message: 'Institute level verification passed. Nodal Welfare Officer review underway.',
        type: 'info',
        actionType: 'open_application',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      AppNotificationModel(
        id: 'fallback-4',
        studentId: 'demo-student',
        title: 'Scholarship Application Deadline Approaching',
        message: 'Renewal window for Central Sector Post-Matric ST closes in 5 days.',
        type: 'warning',
        actionType: 'open_application',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const themeBg = Color(0xFFFFF5F6);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, l10n),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadNotifications,
                color: const Color(0xFF4B2127),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.recentUpdatesLabel ?? 'RECENT UPDATES',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: Color(0xFF4B2127),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n?.notificationsTitle ?? 'Notifications',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF36151C),
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n?.notificationsDesc ??
                            'Important alerts and status updates for your scholarship applications.',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF36151C),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: CircularProgressIndicator(color: Color(0xFF4B2127)),
                          ),
                        )
                      else
                        _buildNotificationsList(l10n),
                      const SizedBox(height: 32),
                      _buildFooter(l10n),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations? l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF4B2127)),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.studentAlertsLabel ?? 'STUDENT ALERTS',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Color(0xFF4B2127),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n?.notificationsTitle ?? 'Notifications',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF36151C),
                    ),
                  ),
                ],
              ),
            ],
          ),
Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.bolt, color: Color(0xFFE65100)),
                tooltip: 'Simulate Floating Alert',
                onPressed: () {
                  PushNotificationService().triggerDemoFloatingBanner();
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Color(0xFF4B2127)),
                tooltip: 'Refresh Notifications',
                onPressed: _loadNotifications,
              ),
              const SizedBox(width: 4),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5D5D8),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Text('R', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4B2127))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(AppLocalizations? l10n) {
    if (_notifications.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'No notifications right now. You are all caught up!',
            style: TextStyle(color: Color(0xFF757575)),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < _notifications.length; i++) ...[
            _buildNotificationRow(_notifications[i], i == _notifications.length - 1),
            if (i < _notifications.length - 1)
              const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          ]
        ],
      ),
    );
  }

Widget _buildNotificationRow(AppNotificationModel notif, bool isLast) {
    IconData icon = Icons.info_outline;
    Color iconColor = const Color(0xFF4B2127);
    Color bgColor = const Color(0xFFFBE9EB);

    switch (notif.type.toLowerCase()) {
      case 'payment':
        icon = Icons.account_balance_wallet_outlined;
        iconColor = const Color(0xFF1B5E20);
        bgColor = const Color(0xFFE8F5E9);
        break;
      case 'alert':
      case 'deficiency':
        icon = Icons.error_outline;
        iconColor = const Color(0xFFB71C1C);
        bgColor = const Color(0xFFFFEBEE);
        break;
      case 'success':
        icon = Icons.check_circle_outline;
        iconColor = const Color(0xFF2E7D32);
        bgColor = const Color(0xFFE8F5E9);
        break;
      case 'warning':
        icon = Icons.warning_amber_rounded;
        iconColor = const Color(0xFFE65100);
        bgColor = const Color(0xFFFFF3E0);
        break;
      default:
        icon = Icons.notifications_none;
        iconColor = const Color(0xFF4B2127);
        bgColor = const Color(0xFFFBE9EB);
    }

    final timeStr = _formatRelativeTime(notif.createdAt);

    return InkWell(
      onTap: () {
        if (!notif.isRead) {
          SupabaseService.markNotificationAsRead(notif.id);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: isLast ? 24 : 20,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                if (!notif.isRead)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4B2127),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.bold,
                            color: const Color(0xFF36151C),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeStr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.message,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF36151C),
                      height: 1.35,
                    ),
                  ),
                  if (notif.actionType != null && notif.actionType!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _buildActionButton(context, notif),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, AppNotificationModel notif) {
    String label = 'View Details';
    IconData icon = Icons.arrow_forward;
    Color btnColor = const Color(0xFF5D2A33);

    final act = notif.actionType?.toLowerCase() ?? '';
    if (act == 'open_application') {
      label = 'View Application Status';
      icon = Icons.assignment_outlined;
    } else if (act == 'upload_document') {
      label = 'Upload via DigiVault';
      icon = Icons.upload_file_outlined;
      btnColor = const Color(0xFFB71C1C);
    } else if (act == 'view_payment') {
      label = 'View Disbursement Receipt';
      icon = Icons.receipt_long_outlined;
      btnColor = const Color(0xFF1B5E20);
    }

    return OutlinedButton.icon(
      onPressed: () {
        if (!notif.isRead) {
          SupabaseService.markNotificationAsRead(notif.id);
        }
        if (act == 'open_application') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CheckScholarshipStatusScreen(),
            ),
          );
        } else if (act == 'upload_document') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DigivaultScreen(),
            ),
          );
        } else if (act == 'view_payment') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ReceiptScreen(),
            ),
          );
        }
      },
      icon: Icon(icon, size: 14, color: btnColor),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: btnColor,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: BorderSide(color: btnColor.withValues(alpha: 0.3)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  String _formatRelativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Widget _buildFooter(AppLocalizations? l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.verified_user, size: 16, color: Color(0xFF4B2127)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            l10n?.alertsTriggeredByPortal ??
                'Alerts are automatically triggered by the National Tribal Scholarship Portal and PFMS APBS Gateway.',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF757575),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
