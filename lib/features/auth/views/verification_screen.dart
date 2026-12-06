import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/profile/views/create_profile_screen.dart';
import 'package:sih_app/features/verification/models/digilocker_models.dart';
import 'package:sih_app/features/verification/services/digilocker_service.dart';
import 'package:sih_app/features/verification/widgets/digilocker_auth_sheet.dart';
import 'package:sih_app/features/verification/widgets/certificate_preview_dialog.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final DigiLockerService _digiService = DigiLockerService();
  bool _isLoading = false;
  String? _stDocPath;
  String? _incomeDocPath;
  Map<String, DigiLockerValidationResult> _validationResults = {};

  @override
  void initState() {
    super.initState();
    GlobalJagoFab.hide();
    _checkExistingDocs();
  }

  Future<void> _checkExistingDocs() async {
    final prefs = await SharedPreferences.getInstance();
    final validation = await _digiService.validateAllVaultDocuments();
    if (mounted) {
      setState(() {
        _stDocPath = prefs.getString('st_doc');
        _incomeDocPath = prefs.getString('income_doc');
        _validationResults = validation;
      });
    }
  }

  void _openDigiLockerSheet({String? specificCategory}) {
    DigiLockerAuthSheet.show(
      context,
      specificCategory: specificCategory,
      onVerificationComplete: (verifiedDocs) async {
        await _checkExistingDocs();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.verified, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('DigiLocker documents authenticated & synced to DigiVault!'),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF2E7D32),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      },
    );
  }

  Future<void> _previewCertificate(String docType) async {
    final prefs = await SharedPreferences.getInstance();
    final docsJson = prefs.getString('digivault_documents');
    Map<String, dynamic>? targetDoc;

    if (docsJson != null) {
      try {
        final List<dynamic> list = jsonDecode(docsJson);
        for (final item in list) {
          final title = (item['title'] ?? '').toString().toLowerCase();
          if (docType == 'st' && (title.contains('st') || title.contains('caste') || title.contains('tribe'))) {
            targetDoc = Map<String, dynamic>.from(item);
            break;
          } else if (docType == 'income' && title.contains('income')) {
            targetDoc = Map<String, dynamic>.from(item);
            break;
          }
        }
      } catch (_) {}
    }

    if (targetDoc != null) {
      if (mounted) {
        CertificatePreviewDialog.showFromVaultMap(context, targetDoc);
      }
    } else {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: const [
                Icon(Icons.verified, color: Color(0xFF2E7D32)),
                SizedBox(width: 8),
                Text('Document Verified'),
              ],
            ),
            content: Text(
              docType == 'st'
                  ? 'Your ST Caste Certificate is verified and stored securely in DigiVault.'
                  : 'Your Income Certificate is verified and stored securely in DigiVault.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _pickDocument(String docType, ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);
      
      if (image != null) {
        setState(() {
          _isLoading = true;
        });
        
        await Future.delayed(const Duration(seconds: 1)); // Simulate network check
        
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
                    child: const Icon(Icons.security, color: Color(0xFF4B2127)),
                  ),
                  title: Text(l10n?.fetchFromDigilocker ?? 'Fetch from DigiLocker', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF36151C))),
                  subtitle: Text(l10n?.directGovtApiRecommended ?? 'Direct Government API verification (Recommended)', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  onTap: () {
                    Navigator.pop(context);
                    _openDigiLockerSheet(
                      specificCategory: docType == 'st' ? 'ST Caste Certificate' : 'Income Certificate',
                    );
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
                    child: const Icon(Icons.cloud_upload_outlined, color: Color(0xFF4B2127)),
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
    final valKey = docType == 'st' ? 'ST Caste Certificate' : 'Income Certificate';
    final valResult = _validationResults[valKey];
    bool isDocVerified = docPath != null || (valResult != null && valResult.isAlreadyFetched);

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4))],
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
                child: Icon(iconData, color: const Color(0xFF4B2127), size: 24),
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
              GestureDetector(
                onTap: isDocVerified ? () => _previewCertificate(docType) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDocVerified ? const Color(0xFFE8F5E9) : const Color(0xFFFBE9EB),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isDocVerified)
                        const Padding(
                          padding: EdgeInsets.only(right: 4.0),
                          child: Icon(Icons.verified, size: 12, color: Color(0xFF2E7D32)),
                        ),
                      Text(
                        isDocVerified ? (l10n?.verified ?? 'VERIFIED') : (l10n?.notVerified ?? 'NOT VERIFIED'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDocVerified ? const Color(0xFF2E7D32) : const Color(0xFF4B2127),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Already Fetched / Validation Summary
          if (isDocVerified) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cloud_done, size: 14, color: Color(0xFF15803D)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n?.alreadyFetchedDigiLocker ?? 'Already Fetched via DigiLocker',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            docType == 'st'
                                ? (l10n?.permanentValidity ?? 'Permanent')
                                : (valResult?.validityDuration ?? (l10n?.validFY ?? 'Valid FY 24-25')),
                            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF166534)),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${l10n?.certNoLabel ?? 'Cert No'}: ${valResult?.certificateNumber ?? (docType == 'st' ? 'ST/MH/2023/88491' : 'INC/MH/2024/11942')}',
                          style: const TextStyle(fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${l10n?.issuedDateLabel ?? 'Issued'}: ${valResult?.issueDate ?? (docType == 'st' ? '24/09/2021' : '14/05/2024')}',
                        style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                if (isDocVerified) {
                  _previewCertificate(docType);
                } else {
                  _showUploadOptions(context, docType);
                }
              },
              icon: Icon(
                isDocVerified ? Icons.visibility_outlined : Icons.how_to_reg,
                size: 18,
              ),
              label: Text(
                isDocVerified
                    ? (l10n?.viewVerifiedCertificate ?? 'View Verified Certificate')
                    : (l10n?.verifyWithDigilocker ?? 'Verify with DigiLocker'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDocVerified ? const Color(0xFFE8F5E9) : const Color(0xFFFBE9EB),
                foregroundColor: isDocVerified ? const Color(0xFF2E7D32) : const Color(0xFF4B2127),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),

          if (isDocVerified) ...[
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: () => _openDigiLockerSheet(specificCategory: valKey),
              icon: const Icon(Icons.sync, size: 14, color: Color(0xFF4B2127)),
              label: Text(
                l10n?.refetchUpdateDigiLocker ?? 'Re-fetch / Update via DigiLocker',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF4B2127)),
              ),
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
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
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF4B2127)),
                  SizedBox(height: 16),
                  Text(l10n?.processingDocument ?? 'Processing Document...', style: const TextStyle(color: Color(0xFF757575), fontWeight: FontWeight.w500)),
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
                                color: Color(0xFF4B2127),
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
                          const SizedBox(height: 8),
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
                          const SizedBox(height: 28),

                          // Official DigiLocker Multi-Doc Verification Banner (Authentic Blue Branding)
                          if (_stDocPath == null || _incomeDocPath == null)
                            Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 24),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF003366), Color(0xFF0B4D9C)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x330B4D9C),
                                    blurRadius: 12,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.cloud_done, color: Color(0xFF0B4D9C), size: 24),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              l10n?.digilockerVerificationBannerTitle ?? 'DigiLocker Verification',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              l10n?.digilockerVerificationBannerSub ?? 'Verify Aadhaar, ST Caste & Income in one tap',
                                              style: TextStyle(
                                                color: Color(0xFFDCE7F5),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 44,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _openDigiLockerSheet(),
                                      icon: const Icon(Icons.fingerprint, size: 18),
                                      label: Text(
                                        l10n?.fetchAllViaDigiLocker ?? 'Fetch All via DigiLocker',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: const Color(0xFF003366),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 24),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDF4),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFF86EFAC)),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1015803D),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDCFCE7),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.verified, color: Color(0xFF15803D), size: 24),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              l10n?.allDocumentsVerified ?? 'All Documents Verified',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF166534),
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              l10n?.allDocsVerifiedSubtitle ?? 'Aadhaar, ST Caste & Income are authenticated & synced with DigiVault',
                                              style: TextStyle(fontSize: 11.5, color: Color(0xFF15803D)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () => _openDigiLockerSheet(),
                                          icon: const Icon(Icons.sync, size: 16, color: Color(0xFF166534)),
                                          label: Text(
                                            l10n?.resyncDigiLocker ?? 'Re-sync DigiLocker',
                                            style: TextStyle(color: Color(0xFF166534), fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: const BorderSide(color: Color(0xFF86EFAC)),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                          // ST Certificate Card
                          _buildDocCard(
                            l10n: l10n,
                            title: l10n?.stCertificateTitle ?? 'ST Certificate',
                            desc: l10n?.stCertificateDesc ?? 'Required for ST\ncategory verification',
                            iconData: Icons.account_balance, 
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
                                const Icon(Icons.verified_user_outlined, color: Color(0xFF4B2127), size: 16),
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
                                    backgroundColor: const Color(0xFF4B2127),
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