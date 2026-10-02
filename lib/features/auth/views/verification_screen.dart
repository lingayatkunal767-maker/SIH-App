import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/profile/views/create_profile_screen.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _isLoading = false;
  String? _stDocPath;
  String? _incomeDocPath;

  @override
  void initState() {
    super.initState();
    _checkExistingDocs();
  }

  Future<void> _checkExistingDocs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _stDocPath = prefs.getString('st_doc');
      _incomeDocPath = prefs.getString('income_doc');
    });
  }

  Future<void> _pickDocument(String docType, ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);
      
      if (image != null) {
        setState(() {
          _isLoading = true;
        });
        
        await Future.delayed(const Duration(seconds: 2)); // Simulate network check
        
        final prefs = await SharedPreferences.getInstance();
        if (docType == 'st') {
          await prefs.setString('st_doc', image.path);
          _stDocPath = image.path;
        } else {
          await prefs.setString('income_doc', image.path);
          _incomeDocPath = image.path;
        }

        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Failed to select file: $e')),
        );
      }
    }
  }

  void _showUploadOptions(BuildContext context, String docType) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFF5F6),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n?.chooseUploadSource ?? 'Choose Upload Source',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF36151C)),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFFBE9EB), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.security, color: Color(0xFF7A3E48)),
                  ),
                  title: Text(l10n?.fetchFromDigilocker ?? 'Fetch from DigiLocker', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF36151C))),
                  onTap: () {
                    Navigator.pop(context);
                    _pickDocument(docType, ImageSource.gallery);
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Divider(color: Colors.black12),
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFFBE9EB), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.cloud_upload_outlined, color: Color(0xFF7A3E48)),
                  ),
                  title: Text(l10n?.uploadFromMobile ?? 'Upload from Mobile Drive', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF36151C))),
                  onTap: () {
                    Navigator.pop(context);
                    _pickDocument(docType, ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDocCard({
    required AppLocalizations? l10n,
    required String title,
    required String desc,
    required IconData iconData,
    required String? docPath,
    required String docType,
  }) {
    bool isVerified = docPath != null;

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBE9EB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconData, color: const Color(0xFF7A3E48), size: 24),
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
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF36151C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isVerified ? const Color(0xFFE8F5E9) : const Color(0xFFFBE9EB),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isVerified ? (l10n?.verified ?? 'VERIFIED') : (l10n?.notVerified ?? 'NOT VERIFIED'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isVerified ? const Color(0xFF2E7D32) : const Color(0xFF7A3E48),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => _showUploadOptions(context, docType),
              icon: Icon(isVerified ? Icons.check_circle_outline : Icons.how_to_reg, size: 18),
              label: Text(
                isVerified ? (l10n?.verified ?? 'Document Verified') : (l10n?.verifyWithDigilocker ?? 'Verify with DigiLocker'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isVerified ? const Color(0xFFE8F5E9) : const Color(0xFFFBE9EB),
                foregroundColor: isVerified ? const Color(0xFF2E7D32) : const Color(0xFF7A3E48),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F6),
      body: SafeArea(
        child: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF7A3E48)),
                  SizedBox(height: 16),
                  Text('Processing Document...', style: TextStyle(color: Color(0xFF757575), fontWeight: FontWeight.w500)),
                ],
              ),
            )
          : Column(
              children: [
                // App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, color: Color(0xFF36151C)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.dhritiMota ?? 'DHRITI • MOTA',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF7A3E48),
                                letterSpacing: 1.0,
                              ),
                            ),
                            Text(
                              l10n?.documentVerificationTitle ?? 'Document Verification',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF36151C),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.help_outline, color: Color(0xFF36151C), size: 22),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBE9EB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 20,
                          height: 20,
                          color: const Color(0xFF36151C),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Center aligned header logo
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFBE9EB),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/app_logo.png',
                                width: 48,
                                height: 48,
                                color: const Color(0xFF36151C),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                              color: Color(0xFF36151C),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n?.govtOfIndia ?? 'Government of India',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Title
                          Text(
                            l10n?.verifyYourDocuments ?? 'Verify Your Documents',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'serif',
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF36151C),
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Subtitle
                          Text(
                            l10n?.connectDigilockerDesc ?? 'Connect with DigiLocker to securely verify\nyour ST and income certificates.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey.shade800,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // ST Certificate Card
                          _buildDocCard(
                            l10n: l10n,
                            title: l10n?.stCertificateTitle ?? 'ST Certificate',
                            desc: l10n?.stCertificateDesc ?? 'Required for ST\ncategory verification',
                            iconData: Icons.military_tech_outlined, 
                            docPath: _stDocPath,
                            docType: 'st',
                          ),

                          // Income Certificate Card
                          _buildDocCard(
                            l10n: l10n,
                            title: l10n?.incomeCertificateTitle ?? 'Income Certificate',
                            desc: l10n?.incomeCertificateDesc ?? 'Required for\nscholarship eligibility',
                            iconData: Icons.currency_rupee,
                            docPath: _incomeDocPath,
                            docType: 'income',
                          ),
                          
                          const SizedBox(height: 16),

                          // Directly Authenticated Note
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFBE9EB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified_user_outlined, color: Color(0xFF7A3E48), size: 16),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n?.directlyAuthenticatedInfo ?? 'Directly authenticated via Government of India\nDigiLocker API',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF36151C),
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                ],
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Bottom Actions
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: (_stDocPath != null && _incomeDocPath != null)
                                      ? () {
                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(builder: (context) => const CreateProfileScreen()),
                                          );
                                        }
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF7A3E48),
                                    disabledBackgroundColor: const Color(0xFFD7CCC8),
                                    foregroundColor: Colors.white,
                                    disabledForegroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    l10n?.continueButton ?? 'Continue',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n?.reusedDocumentsInfo ?? 'Your verified documents can be reused in DHRITI\nwhere permitted.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF36151C),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.lock_outline, size: 12, color: Color(0xFF36151C)),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      l10n?.protectedNspProtocol ?? 'PROTECTED BY NATIONAL SCHOLARSHIP PORTAL (NSP)\nPROTOCOL',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF36151C),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
}
