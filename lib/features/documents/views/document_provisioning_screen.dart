import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/home/views/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/core/services/storage_service.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';

class UploadedDoc {
  final String title;
  final String source;
  final String status;
  final String? path;

  UploadedDoc({
    required this.title,
    required this.source,
    required this.status,
    this.path,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'source': source,
    'status': status,
    'path': path,
  };

  factory UploadedDoc.fromJson(Map<String, dynamic> json) => UploadedDoc(
    title: json['title'],
    source: json['source'],
    status: json['status'],
    path: json['path'],
  );
}

class DocumentProvisioningScreen extends StatefulWidget {
  final bool isFromCreateAccount;
  const DocumentProvisioningScreen({super.key, this.isFromCreateAccount = false});

  @override
  State<DocumentProvisioningScreen> createState() => _DocumentProvisioningScreenState();
}

class _DocumentProvisioningScreenState extends State<DocumentProvisioningScreen> {
  static const Color _primaryRed = Color(0xFF4B2127);
  static const Color _bgColor = Color(0xFFFFF5F6);
  static const Color _softPink = Color(0xFFFBE9EB);
  static const Color _borderColor = Color(0xFFE5D5D8);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF4B2127);

  String _selectedDocumentKey = 'docAadhar';
  final List<UploadedDoc> _uploadedDocs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isFromCreateAccount) {
      GlobalJagoFab.hide();
    }
    _loadSavedDocs();
  }

  Future<void> _loadSavedDocs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? docsJson = prefs.getString('saved_documents_list');
    if (docsJson != null) {
      final List<dynamic> decoded = jsonDecode(docsJson);
      setState(() {
        _uploadedDocs.clear();
        _uploadedDocs.addAll(decoded.map((e) => UploadedDoc.fromJson(e)).toList());
      });
    }
  }

  Future<void> _saveDocsPermanently() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_uploadedDocs.map((e) => e.toJson()).toList());
    await prefs.setString('saved_documents_list', encoded);
    
    // Also save to digivault shared prefs so they appear in DigiVault screen
    final String? vaultJson = prefs.getString('digivault_documents');
    List<dynamic> vaultDocs = vaultJson != null ? jsonDecode(vaultJson) : [];
    
    for (var doc in _uploadedDocs) {
      vaultDocs.add({
        'title': doc.title,
        'subtitle': doc.source == 'digilocker' ? 'Verified via DigiLocker' : 'Uploaded from device',
        'isVerified': doc.source == 'digilocker',
      });
    }
    
    await prefs.setString('digivault_documents', jsonEncode(vaultDocs));
  }

  Map<String, String> _getDocumentOptions(AppLocalizations? l10n) {
    return {
      'docAadhar': l10n?.docAadhar ?? 'Aadhaar Card',
      'docSSCMarksheet': 'SSC Marksheet (10th)',
      'docHSCMarksheet': 'HSC Marksheet (12th)',
      'docSemMarksheet': 'Semester Marksheet',
      'docNationalityDomicile': 'Nationality and Domicile Certificate',
      'docRationCard': l10n?.docRationCard ?? 'Ration Card',
      'docBankPassbook': 'Bank Passbook',
      'docCasteValidity': l10n?.docCasteValidity ?? 'Caste Validity',
      'stCasteCertificate': l10n?.stCasteCertificate ?? 'ST (Caste) Certificate',
      'incomeCertificate': l10n?.incomeCertificate ?? 'Income Certificate',
      'docBonafide': 'Bonafide Certificate',
      'docGapCertificate': 'Gap Certificate',
      'docFeeReceipt': 'Fee Receipt',
      'docOther': 'Other',
    };
  }

  Future<void> _handleDigilockerFetch(String docTitle) async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        _uploadedDocs.add(UploadedDoc(
          title: docTitle,
          source: 'digilocker',
          status: 'Verified',
        ));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document successfully fetched via DigiLocker.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _handleDriveUpload(String docTitle) async {
    try {
      final result = await FilePicker.pickFile(type: FileType.any);
      
      if (result != null) {
        setState(() => _isLoading = true);
        
        final student = SupabaseService.currentStudent;
        if (student == null) throw Exception('No student logged in');

        final bytes = await result.readAsBytes();
        final path = result.path;
        final fileName = path != null ? path.split('/').last : 'document.pdf';
        final ext = fileName.split('.').last.toLowerCase();
        
        String mimeType = 'application/pdf';
        if (ext == 'jpg' || ext == 'jpeg') mimeType = 'image/jpeg';
        if (ext == 'png') mimeType = 'image/png';
        if (ext == 'webp') mimeType = 'image/webp';

        String titleToSave = docTitle;

        final fileUrl = await StorageService.uploadDocument(
          studentId: student.id,
          docType: _selectedDocumentKey,
          fileBytes: bytes,
          mimeType: mimeType,
          fileName: fileName,
        );

        if (fileUrl != null) {
          await Supabase.instance.client.from('student_documents').insert({
            'student_id': student.id,
            'doc_type': _selectedDocumentKey,
            'file_url': fileUrl,
            'file_name': titleToSave,
            'mime_type': mimeType,
          });

          if (mounted) {
            setState(() {
              _isLoading = false;
              _uploadedDocs.add(UploadedDoc(
                title: titleToSave,
                source: 'upload',
                status: 'Uploaded',
                path: fileUrl,
              ));
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Document successfully uploaded.'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          throw Exception('Failed to upload to server');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _finishProfileCreation() async {
    await _saveDocsPermanently();
    if (!mounted) return;
    
<<<<<<< Updated upstream
    // Show success dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Profile created successfully!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your account will now open.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  GlobalJagoFab.show();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (Route<dynamic> route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
=======
    if (widget.isFromCreateAccount) {
      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Profile created successfully!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
>>>>>>> Stashed changes
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Your account will now open.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                      (Route<dynamic> route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Go to Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = _getDocumentOptions(l10n);
    final String currentTitle = options[_selectedDocumentKey] ?? 'Document';
    
    // Check if currently selected is already uploaded
    final bool isAlreadyUploaded = _uploadedDocs.any((doc) => doc.title == currentTitle);

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DHRITI • MOTA',
              style: TextStyle(
                color: _textMid,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              'Identity Verification',
              style: TextStyle(
                color: _textDark,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.school, color: _primaryRed, size: 28),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              // Large Emblem
              const Icon(Icons.school, size: 64, color: _primaryRed),
              const SizedBox(height: 8),
              
              const Text(
                'MINISTRY OF TRIBAL AFFAIRS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: _textDark,
                ),
              ),
              Text(
                'Government of India',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 24),
              const Text(
                'Upload Your Documents',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _primaryRed,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose documents from DigiLocker to store\nsecurely in DigiVault.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _textMid,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Select Document Type',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              
              // Dropdown
              Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderColor),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedDocumentKey,
                      icon: const Icon(Icons.keyboard_arrow_down, color: _textMid),
                      items: options.entries.map((entry) {
                        return DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(
                            entry.value,
                            style: const TextStyle(
                              color: _textDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedDocumentKey = val);
                      },
                    ),
                  ),
                ),
              
              const SizedBox(height: 16),
              
              // Action Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryRed.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _softPink,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.assignment_ind, color: _primaryRed, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Required for scholarship eligibility verification',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          isAlreadyUploaded ? Icons.check_circle : Icons.circle, 
                          size: 14, 
                          color: isAlreadyUploaded ? Colors.green : Colors.grey.shade400
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isAlreadyUploaded ? 'Status: Uploaded' : 'Status: Not Uploaded',
                          style: TextStyle(
                            fontSize: 13,
                            color: isAlreadyUploaded ? Colors.green.shade700 : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    if (!isAlreadyUploaded) ...[
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : () => _handleDigilockerFetch(currentTitle),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _softPink,
                                  foregroundColor: _primaryRed,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: _isLoading 
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: _primaryRed, strokeWidth: 2))
                                    : const Icon(Icons.cloud_download, size: 20),
                                label: const Text('Fetch via DigiLocker', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: _isLoading ? null : () => _handleDriveUpload(currentTitle),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _textDark,
                                  side: const BorderSide(color: _borderColor),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.upload_file, size: 20),
                                label: const Text('Upload from drive', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'DigiLocker fetch is automatic. If fetch fails, you will be prompted to try again.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline, color: Colors.green.shade700, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Document Secured',
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ],
                ),
              ),
              
              if (_uploadedDocs.isNotEmpty) ...[
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'STORED IN DIGIVAULT (${_uploadedDocs.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _textMid,
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.lock_outline, size: 14, color: _primaryRed),
                        SizedBox(width: 4),
                        Text(
                          'Encrypted 256-bit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _primaryRed,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // List of stored docs
                ..._uploadedDocs.map((doc) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _softPink,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.verified, color: _primaryRed, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Stored in DigiVault · ${doc.source == 'digilocker' ? 'Verified via DigiLocker' : 'Uploaded manually'}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _softPink,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check, size: 12, color: _primaryRed),
                            const SizedBox(width: 2),
                            const Text(
                              'Stored',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _primaryRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
              ],
              
              const SizedBox(height: 32),
              
              // Bottom Buttons
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _finishProfileCreation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save & Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (widget.isFromCreateAccount) ...[
                const SizedBox(height: 16),
                
                TextButton(
                  onPressed: _finishProfileCreation,
                  style: TextButton.styleFrom(
                    foregroundColor: _textMid,
                  ),
                  child: const Text(
                    'Skip for now & add later',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
              
              const SizedBox(height: 24),
              
              // Footer text
              const Text(
                'Your documents are securely stored in DigiVault and\ncan be reused across all Ministry scholarship schemes.',
                style: TextStyle(
                  fontSize: 12,
                  color: _textDark,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text.rich(
                TextSpan(
                  children: [
                    WidgetSpan(
                      child: Padding(
                        padding: EdgeInsets.only(right: 4.0),
                        child: Icon(Icons.security, size: 14, color: _primaryRed),
                      ),
                      alignment: PlaceholderAlignment.middle,
                    ),
                    TextSpan(
                      text: 'Protected by National Scholarship Portal (NSP) Protocol',
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _textMid,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
