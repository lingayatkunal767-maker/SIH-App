import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/home/views/home_screen.dart';

class DocumentCheckingScreen extends StatelessWidget {
  final String? documentName;
  final String? applicationRef;
  const DocumentCheckingScreen({
    super.key,
    this.documentName,
    this.applicationRef,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF4B2127);
    final lightBeige = const Color(0xFFFBE9EB); // For the eLocker Sync badge
    final lightPink = const Color(0xFFFDECE4); // For checking pill and icon block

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
                        l10n?.applicationsTitle ?? 'Applications',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF36151C),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: lightPink,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.account_balance, color: Color(0xFF4B2127), size: 20),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryBrown,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${l10n?.applicationRefLabel ?? 'APPLICATION REF'} ',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF4B2127),
                              letterSpacing: 1.0,
                            ),
                          ),
                          TextSpan(
                            text: applicationRef ?? '#MOTA-2024-08172',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF36151C),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: lightBeige,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      l10n?.eLockerSyncBadge ?? 'e-Locker Sync',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4B2127),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      // White Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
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
                          children: [
                            // Icon Block
                            SizedBox(
                              width: 80,
                              height: 80,
                              child: Stack(
                                children: [
                                  Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      color: lightPink,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.description, color: Color(0xFF4B2127), size: 32),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4B2127)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Texts
                            Text(
                              documentName ?? (l10n?.incomeCertificateTitle ?? 'Income Certificate'),
                              style: const TextStyle(
                                fontSize: 24,
                                fontFamily: 'Times New Roman',
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF36151C),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n?.stateRevenueRegistry ?? 'State Revenue & Land Registry • Issued 2024',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4B2127),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),

                            // Checking Pill
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDF0EC),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: primaryBrown,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n?.statusCheckingBadge ?? 'Checking',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: primaryBrown,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),

                            // Timeline
                            _buildTimelineStep(
                              title: l10n?.statusUploadedTitle ?? 'Uploaded',
                              subtitle: l10n?.statusUploadedDesc ?? 'Document securely received',
                              isCompleted: true,
                            ),
                            _buildTimelineStep(
                              title: l10n?.statusCheckingTitle ?? 'Checking',
                              subtitle: l10n?.statusCheckingDesc ?? 'Automated seal & validity validation',
                              isCurrent: true,
                            ),
                            _buildTimelineStep(
                              title: l10n?.statusVerifiedTitle ?? 'Verified',
                              subtitle: l10n?.statusVerifiedDesc ?? 'Ready for final dossier submission',
                              isPending: true,
                              isLast: true,
                            ),
                            const SizedBox(height: 40),

                            // Bottom Text
                            Text(
                              l10n?.documentBeingChecked ?? 'Your document is being checked.',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF36151C),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Footer Note
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFBE9EB),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.account_balance, color: Color(0xFF4B2127), size: 12),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n?.nationalTribalPortalFooter ?? 'NATIONAL TRIBAL SCHOLARSHIP PORTAL • DIRECT BENEFIT TRANSFER',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4B2127),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Done Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n?.applicationUnderVerificationMsg ?? 'Application is under verification'),
                                backgroundColor: const Color(0xFF2E8B57), // Green color for success/info
                                duration: const Duration(seconds: 3),
                              ),
                            );
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const HomeScreen()),
                              (route) => false,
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
                          child: Text(
                            l10n?.doneBtn ?? 'Done',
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
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required String subtitle,
    bool isCompleted = false,
    bool isCurrent = false,
    bool isPending = false,
    bool isLast = false,
  }) {
    final primaryBrown = const Color(0xFF4B2127);
    final lightBeige = const Color(0xFFF3E8DF);
    final lineColor = isCompleted ? primaryBrown : lightBeige;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            // Icon / Dot
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isCompleted ? lightBeige : (isCurrent ? primaryBrown : const Color(0xFFFDF0EC)),
                shape: BoxShape.circle,
              ),
              child: isCompleted
                  ? Icon(Icons.check, size: 14, color: primaryBrown)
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
            // Line down
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: lineColor,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isPending ? const Color(0xFF4B2127) : const Color(0xFF36151C),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isPending ? const Color(0xFF4B2127) : const Color(0xFF36151C),
                ),
              ),
              if (!isLast) const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav(AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5D5D8))),
      ),
      child: BottomNavigationBar(
        currentIndex: 1, // Applications tab
        onTap: (index) {},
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
