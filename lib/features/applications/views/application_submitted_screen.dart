import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/application_details_screen.dart';
import 'package:sih_app/models/application.dart';

class ApplicationSubmittedScreen extends StatelessWidget {
  final ApplicationModel? application;

  const ApplicationSubmittedScreen({super.key, this.application});

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Today';
    return '${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDF9F7);
    final roseCopper = const Color(0xFF4B2127);
    final greenColor = const Color(0xFF4C8561);
    final textColor = const Color(0xFF2C151B);

    final appId = application?.id ?? 'MOTA-PMS-2024-8921';
    final schemeName = application?.courseName ?? 'Post-Matric Scholarship';
    final ayYear = application?.academicYear ?? 'AY 2024–25';
    final submittedDate = _formatDate(application?.submittedAt);
    final statusText = application?.status ?? 'Submitted';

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
                  Text(
                    l10n?.appliedScholarshipsTitle ?? 'Applied Scholarships',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                      fontFamily: 'Times New Roman',
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.notifications_none, color: textColor, size: 24),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFBE9EB),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.school, color: roseCopper, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      // Green Checkmark Box
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: greenColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Icon(Icons.check, color: Colors.white, size: 40),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Title
                      Text(
                        l10n?.applicationSubmittedTitle ?? 'Application Submitted',
                        style: TextStyle(
                          fontSize: 22,
                          fontFamily: 'Times New Roman',
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      
                      // Subtitle
                      Text(
                        '$schemeName • $ayYear',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4B2127),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // First Card (Details)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              l10n?.applicationId ?? 'Application ID',
                              appId,
                              isBold: true,
                              trailingIcon: Icons.copy_outlined,
                            ),
                            _buildDivider(),
                            _buildInfoRow(
                              l10n?.scholarshipLabel ?? 'Scholarship',
                              schemeName,
                            ),
                            _buildDivider(),
                            _buildInfoRow(
                              l10n?.submittedOnLabel ?? 'Submitted on',
                              submittedDate,
                            ),
                            _buildDivider(),
                            _buildInfoRow(
                              l10n?.statusLabel ?? 'Status',
                              statusText,
                              statusColor: greenColor,
                              isLast: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Second Card (Lifecycle)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Application Lifecycle',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildStepper(greenColor, l10n),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Buttons
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ApplicationDetailsScreen(applicationId: application?.id),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: roseCopper,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            l10n?.viewApplicationBtn ?? 'View Application',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: roseCopper,
                            side: BorderSide(color: roseCopper.withOpacity(0.5)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Go to Home',
                            style: TextStyle(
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
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n, roseCopper),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 1,
      color: const Color(0xFFF5F5F5),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false, IconData? trailingIcon, Color? statusColor, bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, isLast ? 16 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4B2127),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (statusColor != null) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isBold || statusColor != null ? FontWeight.w600 : FontWeight.w500,
                      color: statusColor ?? const Color(0xFF2C151B),
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 6),
                  Icon(trailingIcon, size: 16, color: const Color(0xFF4B2127)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper(Color activeColor, AppLocalizations? l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepItem(l10n?.stepSubmitted ?? 'Submitted', true, true, false, activeColor),
        _buildStepItem(l10n?.stepVerification ?? 'Verification', false, false, false, activeColor),
        _buildStepItem(l10n?.stepSanction ?? 'Sanction', false, false, false, activeColor),
        _buildStepItem(l10n?.stepPayment ?? 'Payment', false, false, true, activeColor),
      ],
    );
  }

  Widget _buildStepItem(String title, bool isCompleted, bool isFirst, bool isLast, Color activeColor) {
    final inactiveColor = const Color(0xFFE5D5D8);
    const circleSize = 24.0;
    
    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              // Left line
              Expanded(
                child: Container(
                  height: 1,
                  color: isFirst ? Colors.transparent : inactiveColor,
                ),
              ),
              // Circle
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: isCompleted ? activeColor : Colors.white,
                  shape: BoxShape.circle,
                  border: isCompleted ? null : Border.all(color: inactiveColor, width: 2),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : Center(
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: inactiveColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
              ),
              // Right line
              Expanded(
                child: Container(
                  height: 1,
                  color: isLast ? Colors.transparent : inactiveColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isCompleted ? FontWeight.w600 : FontWeight.w500,
              color: isCompleted ? activeColor : const Color(0xFF4B2127),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(AppLocalizations? l10n, Color roseCopper) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFFBE9EB))),
      ),
      child: BottomNavigationBar(
        currentIndex: 1, // Applications tab
        onTap: (index) {},
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: roseCopper,
        unselectedItemColor: const Color(0xFF4B2127),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n?.navHome ?? 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.check_circle_outline),
            activeIcon: const Icon(Icons.check_circle),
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
