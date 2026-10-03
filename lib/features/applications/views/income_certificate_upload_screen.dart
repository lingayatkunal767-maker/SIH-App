import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sih_app/features/applications/views/digivault_selection_screen.dart';
import 'package:sih_app/features/applications/views/document_checking_screen.dart';

class IncomeCertificateUploadScreen extends StatefulWidget {
  const IncomeCertificateUploadScreen({super.key});

  @override
  State<IncomeCertificateUploadScreen> createState() => _IncomeCertificateUploadScreenState();
}

class _IncomeCertificateUploadScreenState extends State<IncomeCertificateUploadScreen> {
  String? _documentSource; // null if nothing selected, 'digivault', 'digilocker', 'upload'
  bool _isLoading = false;

  Future<void> _handleUpload() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _isLoading = true;
        });
        await Future.delayed(const Duration(seconds: 1)); // simulate upload delay
        setState(() {
          _isLoading = false;
          _documentSource = 'upload';
        });
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
    }
  }

  Future<void> _handleDigivault() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DigivaultSelectionScreen(
          documentTitle: 'Income Certificate (FY 2024–25)',
        ),
      ),
    );
    if (result == true) {
      setState(() {
        _documentSource = 'digivault';
      });
    }
  }

  Future<void> _handleDigilocker() async {
    setState(() {
      _isLoading = true;
    });
    // Simulate fetching from Digilocker
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoading = false;
      _documentSource = 'digilocker';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF7A3E48);
    final lightBeige = const Color(0xFFF3E8DF);
    final greenColor = const Color(0xFF2E8B57);

    return Scaffold(
      backgroundColor: themeBg,
      body: Stack(
        children: [
          SafeArea(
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
                          color: const Color(0xFFFDECE4), // slightly lighter beige
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.account_balance, color: Color(0xFF4E342E), size: 20),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4E342E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.person, color: Colors.white, size: 20),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      // Title block
                      Text(
                        l10n?.documentUploadMta ?? 'DOCUMENT UPLOAD • MTA PORTAL',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF7A5C61),
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n?.incomeCertificateTitle ?? 'Income Certificate',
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
                        l10n?.chooseLinkValidCert ?? 'Choose and link your valid income certificate.',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF7A5C61),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Document Source Label
                      Text(
                        l10n?.chooseDocSource ?? 'CHOOSE DOCUMENT SOURCE',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF7A5C61),
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Digilocker Option
                      _buildSourceOption(
                        isSelected: _documentSource == 'digilocker',
                        icon: Icons.sync_alt,
                        title: 'DigiLocker',
                        subtitle: l10n?.digilockerFetchVerified ?? 'Fetch verified digital document',
                        onTap: _handleDigilocker,
                        primaryBrown: primaryBrown,
                        lightBeige: lightBeige,
                      ),
                      const SizedBox(height: 12),

                      // Digivault Option
                      _buildDigivaultOption(l10n, primaryBrown, lightBeige, greenColor),
                      const SizedBox(height: 12),

                      // Upload Option
                      _buildSourceOption(
                        isSelected: _documentSource == 'upload',
                        icon: Icons.upload_file,
                        title: l10n?.uploadFromPhone ?? 'Upload from Phone',
                        subtitle: l10n?.uploadPhoneDesc ?? 'PDF, JPG or PNG file • Option to take photo',
                        onTap: _handleUpload,
                        primaryBrown: primaryBrown,
                        lightBeige: lightBeige,
                      ),
                      const SizedBox(height: 32),

                      if (_documentSource != null) ...[
                        // Selected Document Label
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n?.selectedDocumentLabel ?? 'SELECTED DOCUMENT',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF7A5C61),
                                letterSpacing: 1.0,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(Icons.check, color: greenColor, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  l10n?.verifiedBadgeGreen ?? 'VERIFIED',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: greenColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Selected Document Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5D5D8)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: lightBeige,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.verified_outlined, color: primaryBrown, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n?.incomeCertificateTitle ?? 'Income Certificate',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF36151C),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          l10n?.annualFamilyIncome ?? 'Annual Family Income',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF7A5C61),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Text('•', style: TextStyle(color: Color(0xFF7A5C61))),
                                        const SizedBox(width: 4),
                                        Text(
                                          _documentSource == 'digivault'
                                              ? (l10n?.fromDigivault ?? 'From DigiVault')
                                              : (_documentSource == 'digilocker' ? 'From DigiLocker' : 'Uploaded File'),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: greenColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _documentSource = null;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDF0EC),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.cached, color: primaryBrown, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        l10n?.changeBtn ?? 'Change',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: primaryBrown,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Continue Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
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
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n?.continueArrowBtn ?? 'Continue',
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
                        const SizedBox(height: 16),
                      ],
                      
                      // Footer
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          l10n?.verifiedDocsLinkDesc ?? 'Verified documents link directly to your scholarship application.',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7A5C61),
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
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
      if (_isLoading)
        Container(
          color: Colors.black.withOpacity(0.3),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
    ],
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    );
  }

  Widget _buildSourceOption({
    required bool isSelected,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color primaryBrown,
    required Color lightBeige,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5D5D8)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: lightBeige,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: primaryBrown, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF36151C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF7A5C61),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFFDF0EC),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chevron_right, color: primaryBrown, size: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDigivaultOption(AppLocalizations? l10n, Color primaryBrown, Color lightBeige, Color greenColor) {
    bool isSelected = _documentSource == 'digivault';
    
    return GestureDetector(
      onTap: _handleDigivault,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFBF6F3) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? primaryBrown : const Color(0xFFE5D5D8),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryBrown,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.folder_special, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DigiVault',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF36151C),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n?.digivaultChooseSaved ?? 'Choose a saved verified document',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF7A5C61),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: primaryBrown,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 16),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFEFE6DD)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.incomeCertificateFy ?? 'Income Certificate (FY 2024–25)',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF36151C),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.check, color: greenColor, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                'Verified • From DigiVault', // Should be translated as well ideally, reusing
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: greenColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: primaryBrown,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        l10n?.selectedBtn ?? 'Selected',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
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
        selectedItemColor: const Color(0xFF7A3E48),
        unselectedItemColor: const Color(0xFF7A5C61),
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
