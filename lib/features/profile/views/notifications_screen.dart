import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDFBF7);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, l10n),
            Expanded(
              child: SingleChildScrollView(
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
                        color: Color(0xFF5D3F2E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n?.notificationsTitle ?? 'Notifications',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1E1E),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n?.notificationsDesc ?? 'Important alerts and status updates for your scholarship applications.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF4A4A4A),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildNotificationsList(l10n),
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

  Widget _buildHeader(BuildContext context, AppLocalizations? l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF5D3F2E)),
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
                      color: Color(0xFF5D3F2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n?.notificationsTitle ?? 'Notifications',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E1E1E),
                    ),
                  ),
                ],
              ),
            ],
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
      ),
    );
  }

  Widget _buildNotificationsList(AppLocalizations? l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildNotificationItem(
            icon: Icons.error_outline,
            title: l10n?.docNeedsCorrection ?? 'Document needs correction',
            subtitle: l10n?.docNeedsCorrectionDesc ?? 'Your Income Certificate needs attention.',
            time: l10n?.time2hAgo ?? '2h ago',
            actionText: l10n?.fixIssue ?? 'Fix Issue',
            hasUnreadBadge: true,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildNotificationItem(
            icon: Icons.assignment_outlined,
            title: l10n?.scholarshipApplication ?? 'Scholarship application',
            subtitle: l10n?.scholarshipAppDesc ?? 'Your application status has changed.',
            time: l10n?.timeYesterday ?? 'Yesterday',
            actionText: l10n?.applicationDetails ?? 'Application Details',
            hasUnreadBadge: true,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildNotificationItem(
            icon: Icons.account_balance_outlined,
            title: l10n?.dbtVerificationRequire ?? 'DBT verification require',
            subtitle: l10n?.dbtVerificationDesc ?? 'Complete DBT verification to receive payments.',
            time: l10n?.time2DaysAgo ?? '2 days ago',
            actionText: l10n?.dbtReadiness ?? 'DBT Readiness',
            hasUnreadBadge: false,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildNotificationItem(
            icon: Icons.calendar_today_outlined,
            title: l10n?.scholarshipDeadline ?? 'Scholarship deadline',
            subtitle: l10n?.scholarshipDeadlineDesc ?? 'Your scholarship application deadline is approaching.',
            time: l10n?.time3DaysAgo ?? '3 days ago',
            actionText: l10n?.scholarshipDetails ?? 'Scholarship Details',
            hasUnreadBadge: false,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required String actionText,
    required bool hasUnreadBadge,
    bool isLast = false,
  }) {
    return Padding(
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
                  color: const Color(0xFFF6EAE1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFF4E342E), size: 20),
              ),
              if (hasUnreadBadge)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF5D3F2E),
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
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E1E1E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4A4A4A),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      actionText,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5D3F2E),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward, size: 14, color: Color(0xFF5D3F2E)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Icon(Icons.chevron_right, size: 20, color: Color(0xFFD4D4D4)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(AppLocalizations? l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.verified_user, size: 16, color: Color(0xFF5D3F2E)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            l10n?.alertsTriggeredByPortal ?? 'Alerts are automatically triggered by the National Tribal Scholarship Portal.',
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
