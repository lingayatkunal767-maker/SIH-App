import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sih_app/features/applications/views/digivault_selection_screen.dart';
import 'package:sih_app/features/applications/views/final_verification_screen.dart';

class ApplicationDocumentsScreen extends StatefulWidget {
  const ApplicationDocumentsScreen({super.key});

  @override
  State<ApplicationDocumentsScreen> createState() => _ApplicationDocumentsScreenState();
}

class _ApplicationDocumentsScreenState extends State<ApplicationDocumentsScreen> {
  bool _isMarksheetExpanded = true;
  bool _isInstitutionExpanded = false;
  bool _marksheetLinked = false;
  bool _institutionLinked = false;
  bool _isLoading = false;

  int get _readyCount => 2 + (_marksheetLinked ? 1 : 0) + (_institutionLinked ? 1 : 0);

  Future<void> _handleUpload(String docType) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? result = await picker.pickImage(source: ImageSource.gallery);
      
      if (result != null) {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(seconds: 1)); // Simulate processing
        if (mounted) {
          setState(() {
            _isLoading = false;
            if (docType == 'marksheet') {
              _marksheetLinked = true;
              _isMarksheetExpanded = false;
            } else {
              _institutionLinked = true;
              _isInstitutionExpanded = false;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document uploaded successfully')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error selecting file')),
        );
      }
    }
  }

  Future<void> _handleDigiSource(String docType, String sourceName) async {
    if (sourceName == 'DigiVault') {
      final selected = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DigivaultSelectionScreen(
            documentTitle: docType == 'marksheet' ? 'Recent Marksheet' : 'Institution Verification Certificate',
          ),
        ),
      );
      
      if (selected == true) {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          setState(() {
            _isLoading = false;
            if (docType == 'marksheet') {
              _marksheetLinked = true;
              _isMarksheetExpanded = false;
            } else {
              _institutionLinked = true;
              _isInstitutionExpanded = false;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Successfully linked from $sourceName')),
          );
        }
      }
    } else {
      // DigiLocker Logic (Simulated)
      setState(() => _isLoading = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fetching from $sourceName...')),
      );
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (docType == 'marksheet') {
            _marksheetLinked = true;
            _isMarksheetExpanded = false;
          } else {
            _institutionLinked = true;
            _isInstitutionExpanded = false;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully linked from $sourceName')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF7A3E48);

    return Stack(
      children: [
        Scaffold(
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
                      const SizedBox(width: 12),
                      Text(
                        l10n?.appliedScholarshipsTitle ?? 'Applied Scholarships',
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
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8DACF),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.account_balance, color: primaryBrown, size: 20),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Area
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n?.documentsHeading ?? 'Documents',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: primaryBrown,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n?.requiredForApplication ?? 'Required for your application',
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF4B2127),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8DACF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            l10n?.fourDocuments ?? '4 Documents',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4E342E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Scholar DigiVault Record Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF3E8DF)),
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
                          // Card Header
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFDF7F2),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(Icons.folder_shared, color: primaryBrown, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          l10n?.scholarDigiVaultRecord ?? 'Scholar DigiVault Record',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF36151C),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8DACF),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    (l10n?.twoOfFourReady ?? '2 OF 4 READY')
                                        .replaceAll('2', '$_readyCount')
                                        .replaceAll('२', '$_readyCount'),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: primaryBrown,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Verified Docs
                          _buildVerifiedDoc(
                            icon: Icons.verified_user,
                            title: l10n?.stCertificate ?? 'ST Certificate',
                            subtitle: l10n?.verifiedFromDigiVault ?? 'Verified • From DigiVault',
                            l10n: l10n,
                          ),
                          _buildDivider(),
                          _buildVerifiedDoc(
                            icon: Icons.money,
                            title: l10n?.incomeCertificate ?? 'Income Certificate (FY 23-24)',
                            subtitle: l10n?.verifiedFromDigiVault ?? 'Verified • From DigiVault',
                            l10n: l10n,
                          ),
                          _buildDivider(),
                          
                          // Required Docs
                          _marksheetLinked
                              ? _buildVerifiedDoc(
                                  icon: Icons.school,
                                  title: l10n?.recentMarksheet ?? 'Recent Marksheet (Class 12 / Degree)',
                                  subtitle: l10n?.verifiedFromDigiVault ?? 'Verified • From DigiVault',
                                  l10n: l10n,
                                )
                              : _buildRequiredDoc(
                                  icon: Icons.school,
                                  title: l10n?.recentMarksheet ?? 'Recent Marksheet (Class 12 / Degree)',
                                  subtitle: l10n?.requiredNotYetLinked ?? 'Required • Not yet linked',
                                  isExpanded: _isMarksheetExpanded,
                                  onAddTap: () {
                                    setState(() {
                                      _isMarksheetExpanded = !_isMarksheetExpanded;
                                      if (_isMarksheetExpanded) _isInstitutionExpanded = false;
                                    });
                                  },
                                  l10n: l10n,
                                  primaryBrown: primaryBrown,
                                  docType: 'marksheet',
                                ),
                          _buildDivider(),
                          _institutionLinked
                              ? _buildVerifiedDoc(
                                  icon: Icons.account_balance,
                                  title: l10n?.institutionVerificationCert ?? 'Institution Verification Certificate',
                                  subtitle: l10n?.verifiedFromDigiVault ?? 'Verified • From DigiVault',
                                  l10n: l10n,
                                )
                              : _buildRequiredDoc(
                                  icon: Icons.account_balance,
                                  title: l10n?.institutionVerificationCert ?? 'Institution Verification Certificate',
                                  subtitle: l10n?.requiredAvailableInDigivault ?? 'Required • Available in DigiVault',
                                  isExpanded: _isInstitutionExpanded,
                                  onAddTap: () {
                                    setState(() {
                                      _isInstitutionExpanded = !_isInstitutionExpanded;
                                      if (_isInstitutionExpanded) _isMarksheetExpanded = false;
                                    });
                                  },
                                  l10n: l10n,
                                  primaryBrown: primaryBrown,
                                  docType: 'institution',
                                ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const FinalVerificationScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBrown,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            l10n?.continueButton ?? 'Continue',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    ),
    if (_isLoading)
      Container(
        color: Colors.black.withOpacity(0.3),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    ],
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 1,
      color: const Color(0xFFF0E5DE),
    );
  }

  Widget _buildVerifiedDoc({
    required IconData icon,
    required String title,
    required String subtitle,
    required AppLocalizations? l10n,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF7F2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF5D4037), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF36151C),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.check, size: 12, color: Color(0xFF4B2127)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4B2127),
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9), // Light green
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 14),
                const SizedBox(width: 4),
                Text(
                  l10n?.verifiedBadge ?? 'Verified',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequiredDoc({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isExpanded,
    required VoidCallback onAddTap,
    required AppLocalizations? l10n,
    required Color primaryBrown,
    required String docType,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF7F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFF5D4037), size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF36151C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4B2127),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: onAddTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D4037),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                  minimumSize: const Size(60, 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(
                  l10n?.addButton ?? 'Add',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isExpanded)
          Container(
            margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF7F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.selectSource ?? 'SELECT SOURCE',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4E342E),
                        letterSpacing: 0.5,
                      ),
                    ),
                    GestureDetector(
                      onTap: onAddTap,
                      child: const Icon(Icons.close, size: 16, color: Color(0xFF4B2127)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildSourceOption(
                        icon: Icons.cloud_download_outlined,
                        title: l10n?.digilockerSource ?? 'DigiLocker',
                        desc: l10n?.digilockerDesc ?? 'Fetch an official document',
                        primaryBrown: primaryBrown,
                        onTap: () => _handleDigiSource(docType, 'DigiLocker'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSourceOption(
                        icon: Icons.account_balance_wallet_outlined,
                        title: l10n?.digivaultSource ?? 'DigiVault',
                        desc: l10n?.digivaultDesc ?? 'Choose an existing saved document',
                        primaryBrown: primaryBrown,
                        onTap: () => _handleDigiSource(docType, 'DigiVault'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSourceOption(
                        icon: Icons.upload_file,
                        title: l10n?.uploadSource ?? 'Upload',
                        desc: l10n?.uploadDesc ?? 'Add a document from the phone',
                        primaryBrown: primaryBrown,
                        onTap: () => _handleUpload(docType),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String title,
    required String desc,
    required Color primaryBrown,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: primaryBrown, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF36151C),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF4B2127),
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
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
        currentIndex: 1, // Applications tab is index 1
        onTap: (index) {},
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
