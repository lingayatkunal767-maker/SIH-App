import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'login_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final Map<String, String> _uploadedDocs = {};

  @override
  void initState() {
    super.initState();
    _loadDocs();
  }

  Future<void> _loadDocs() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> docs = prefs.getStringList('digivault_docs') ?? [];
    if (mounted) {
      setState(() {
        for (var docStr in docs) {
          final map = jsonDecode(docStr);
          _uploadedDocs[map['type']] = map['stored_name'];
        }
      });
    }
  }

  void _removeDocument(String docType) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> docs = prefs.getStringList('digivault_docs') ?? [];
    docs.removeWhere((doc) {
      final map = jsonDecode(doc);
      return map['type'] == docType;
    });
    await prefs.setStringList('digivault_docs', docs);

    if (mounted) {
      setState(() {
        _uploadedDocs.remove(docType);
      });
    }
  }

  bool get _canContinue => 
      _uploadedDocs.containsKey('Aadhaar Identity') && 
      _uploadedDocs.containsKey('Caste Certificate');
  Future<void> _uploadDocument(String docType) async {
    try {
      // Pick a file (PDF, PNG, JPG, etc.)
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      );

      if (result.isNotEmpty && result.first.path != null) {
        final filePath = result.first.path!;
        final extension = filePath.split('.').last.toLowerCase();
        
        // Generate specific name based on docType
        String baseName = docType.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
        String customFileName = '$baseName.$extension';

        final prefs = await SharedPreferences.getInstance();
        List<String> docs = prefs.getStringList('digivault_docs') ?? [];
        
        final newDoc = {
          'type': docType,
          'original_path': filePath,
          'stored_name': customFileName,
          'timestamp': DateTime.now().toIso8601String(),
        };
        
        // Remove previous entry if exists
        docs.removeWhere((doc) {
          final map = jsonDecode(doc);
          return map['type'] == docType;
        });

        docs.add(jsonEncode(newDoc));
        await prefs.setStringList('digivault_docs', docs);

        if (mounted) {
          setState(() {
            _uploadedDocs[docType] = customFileName;
          });
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$customFileName uploaded successfully and saved to DigiVault!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to upload document. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8DF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.account_balance,
                      size: 32,
                      color: Color(0xFF5D3F2E),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Ministry Text
                Text(
                  l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Color(0xFF212121),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Government of India',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Step Indicator (Step 2 of 4)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8DF), // Soft beige background
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    l10n?.step2Of4 ?? 'Step 2 of 4',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723), // Dark brown
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(height: 4, width: 36, decoration: BoxDecoration(color: const Color(0xFF6D4C41), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    Container(height: 4, width: 36, decoration: BoxDecoration(color: const Color(0xFF6D4C41), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    Container(height: 4, width: 36, decoration: BoxDecoration(color: const Color(0xFFF3E8DF), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    Container(height: 4, width: 36, decoration: BoxDecoration(color: const Color(0xFFF3E8DF), borderRadius: BorderRadius.circular(2))),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Title
                Text(
                  l10n?.identitySTVerification ?? 'Identity & ST Verification',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1E1E),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Description
                Text(
                  l10n?.verifyAadhaarSTCert ?? 'Verify your Aadhaar and Scheduled Tribe certificate for seamless scholarship disbursement.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF616161),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                
                // Aadhaar Card
                _buildUploadCard(
                  title: l10n?.aadhaarIdentityVerification ?? 'Aadhaar Identity Verification',
                  description: 'Upload Aadhaar Card (PDF, JPG, PNG)',
                  onUpload: () => _uploadDocument('Aadhaar Identity'),
                  onRemove: () => _removeDocument('Aadhaar Identity'),
                  uploadedFileName: _uploadedDocs['Aadhaar Identity'],
                ),
                const SizedBox(height: 16),
                
                // ST Certificate Card
                _buildUploadCard(
                  title: l10n?.stCasteCertificate ?? 'ST Caste Certificate',
                  description: 'Upload official ST Certificate (PDF, JPG, PNG)',
                  onUpload: () => _uploadDocument('Caste Certificate'),
                  onRemove: () => _removeDocument('Caste Certificate'),
                  uploadedFileName: _uploadedDocs['Caste Certificate'],
                ),
                
                const SizedBox(height: 24),
                
                // Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF3E8DF), width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: Color(0xFF8D6E63),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n?.eligibilityVerifiedDigilocker ?? 'Eligibility will be verified with Central/State digital records via DigiLocker in subsequent steps.',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF616161),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Continue Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _canContinue
                        ? () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (context) => const LoginScreen()),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canContinue ? const Color(0xFF6D4C41) : Colors.grey,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            l10n?.continueButton ?? 'Continue',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Footer security text
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_outline, size: 14, color: Color(0xFF757575)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n?.protectedByNSP ?? 'Protected by National Scholarship Portal (NSP) Security',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF757575),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadCard({
    required String title,
    required String description,
    required VoidCallback onUpload,
    required VoidCallback onRemove,
    String? uploadedFileName,
  }) {
    bool isUploaded = uploadedFileName != null;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isUploaded ? const Color(0xFFF1F8F1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUploaded ? Colors.green.shade300 : const Color(0xFFE0E0E0),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isUploaded ? null : onUpload,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: isUploaded 
                ? Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF212121),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              uploadedFileName,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.green,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: onRemove,
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF0E6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.cloud_upload_outlined, color: Color(0xFF5D3F2E), size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF212121),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF757575),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5D3F2E),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Text(
                          'Select File',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
