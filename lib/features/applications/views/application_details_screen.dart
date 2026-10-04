import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/document_checking_screen.dart';
import 'package:sih_app/features/home/views/home_screen.dart';

class ApplicationDetailsScreen extends StatelessWidget {
  const ApplicationDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF7A3E48);
    final greenColor = const Color(0xFF2E8B57);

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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFE6DD),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.account_balance, color: Color(0xFF4E342E), size: 20),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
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
                              color: Colors.black.withOpacity(0.03),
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
                                Column(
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
                                      l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF36151C),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFBE9EB),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.account_balance, color: Color(0xFF4E342E), size: 20),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                RichText(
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
                                      const TextSpan(
                                        text: 'ST2026001234 ',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF36151C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.copy, size: 14, color: Color(0xFF4B2127)),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFBE9EB),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: primaryBrown,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        l10n?.documentChecking ?? 'DOCUMENT CHECKING',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: primaryBrown,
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
                                Text(
                                  l10n?.applicationProgress ?? 'Application Progress',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF36151C),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDF7F2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    l10n?.step3Of7 ?? 'STEP 3 OF 7',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF7A3E48),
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
                              isCompleted: true,
                              title: l10n?.statusSubmitted ?? 'Submitted',
                              color: greenColor,
                            ),
                            _buildTimelineStep(
                              isCompleted: true,
                              title: l10n?.statusInstituteCheck ?? 'Institute Check',
                              color: greenColor,
                            ),
                            _buildTimelineStep(
                              isCurrent: true,
                              title: l10n?.statusDocumentCheck ?? 'Document Check',
                              subtitle: l10n?.checkingYourDocuments ?? 'Checking your documents',
                              color: primaryBrown,
                            ),
                            _buildTimelineStep(
                              isPending: true,
                              title: l10n?.statusFinalCheck ?? 'Final Check',
                            ),
                            _buildTimelineStep(
                              isPending: true,
                              title: l10n?.statusApproved ?? 'Approved',
                            ),
                            _buildTimelineStep(
                              isPending: true,
                              title: l10n?.statusDbtMandate ?? 'DBT Mandate',
                            ),
                            _buildTimelineStep(
                              isLast: true,
                              isPending: true,
                              title: l10n?.statusPaid ?? 'Paid',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Application Health Card
                      _buildWhiteCard(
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
                                // Circular Progress
                                SizedBox(
                                  width: 90,
                                  height: 90,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      CircularProgressIndicator(
                                        value: 0.8,
                                        strokeWidth: 8,
                                        backgroundColor: primaryBrown,
                                        valueColor: AlwaysStoppedAnimation<Color>(greenColor),
                                      ),
                                      Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              l10n?.fourOfFive ?? '4 / 5',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF36151C),
                                              ),
                                            ),
                                            Text(
                                              l10n?.healthReady ?? 'READY',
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
                                const SizedBox(width: 32),
                                // Health list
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
                                      _buildHealthItem(l10n?.healthDocuments ?? 'Documents', false, primaryBrown),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Action Needed Card
                      _buildWhiteCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n?.actionNeededTitle ?? 'Action Needed',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF36151C),
                                  ),
                                ),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF7A3E48),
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
                                color: const Color(0xFFFDF7F2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded,
                                      color: Color(0xFF7A3E48), size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n?.incomeCertificate ?? 'Income Certificate',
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
                            const SizedBox(height: 4),
                            Text(
                              l10n?.needsCorrection ?? 'Needs correction',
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
                                      builder: (context) => const DocumentCheckingScreen(),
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
                                  'Fix',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Documents and Payment Lists
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DocumentCheckingScreen(),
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
                                color: const Color(0xFFFDF7F2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.description_outlined, color: Color(0xFF4E342E), size: 20),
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
                                    l10n?.documentsSummary ?? '4 ready · 1 need...',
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
                      ),  // close GestureDetector
                      const SizedBox(height: 16),
                      _buildWhiteCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDF7F2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.currency_rupee, color: Color(0xFF4E342E), size: 20),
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
                                    l10n?.notPaidYet ?? 'Not paid yet',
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
                      const SizedBox(height: 16),

                      const SizedBox(height: 32),
                    ],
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

  Widget _buildWhiteCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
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
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isReady ? FontWeight.w600 : FontWeight.w700,
            color: isReady ? const Color(0xFF36151C) : color,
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
    );
  }
}
