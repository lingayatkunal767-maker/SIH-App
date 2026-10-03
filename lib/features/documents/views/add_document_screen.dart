import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/verification/models/digilocker_models.dart';
import 'package:sih_app/features/verification/services/digilocker_service.dart';
import 'package:sih_app/features/verification/widgets/digilocker_auth_sheet.dart';

class AddDocumentScreen extends StatefulWidget {
  const AddDocumentScreen({super.key});

  @override
  State<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends State<AddDocumentScreen> {
  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _borderColor = Color(0xFFEDE0D6);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textMid = Color(0xFF555555);
  static const Color _textLight = Color(0xFF9E9E9E);

  String _selectedDocumentKey = 'docBonafide';
  String _selectedSource = 'digilocker';
  bool _isLoading = false;
  DigiLockerValidationResult? _selectedDocValidation;

  @override
  void initState() {
    super.initState();
    _checkDocumentValidation('Bonafide Student Certificate');
  }

  Future<void> _checkDocumentValidation(String docTitle) async {
    final res = await DigiLockerService().validateDocumentStatus(docTitle);
    if (mounted) {
      setState(() {
        _selectedDocValidation = res;
      });
    }
  }

  Map<String, String> _getDocumentOptions(AppLocalizations? l10n) {
    return {
      'stCasteCertificate': l10n?.stCasteCertificate ?? 'ST Caste Certificate',
      'incomeCertificate': l10n?.incomeCertificate ?? 'Income Certificate',
      'recentMarksheet': l10n?.recentMarksheet ?? 'Recent Marksheet',
      'docDeclaration': l10n?.docDeclaration ?? 'Declaration',
      'docBonafide': l10n?.docBonafide ?? 'Bonafide Student Certificate',
      'docDomicileAndNationality': l10n?.docDomicileAndNationality ?? 'Domicile and Nationality',
      'docRationCard': l10n?.docRationCard ?? 'Ration Card',
    };
  }

  Future<void> _handleContinue(Map<String, String> options) async {
    if (_selectedSource == 'upload') {
      await _pickDocument(options);
    } else {
      final docTitle = options[_selectedDocumentKey] ?? 'Verified Document';
      DigiLockerAuthSheet.show(
        context,
        specificCategory: docTitle,
        onVerificationComplete: (verifiedDocs) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Successfully authenticated $docTitle via DigiLocker!'),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFF2E7D32),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
            Navigator.pop(context, true); // Return true to trigger reload
          }
        },
      );
    }
  }

  Future<void> _pickDocument(Map<String, String> options) async {
    try {
      // Real file picking from mobile drive
      final result = await FilePicker.pickFile(
        type: FileType.any,
      );

      if (result != null) {
        setState(() {
          _isLoading = true;
        });

        // Simulate network processing delay for document parsing
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          final fileName = result.name;
          
          await _saveDocumentToVault(
            title: options[_selectedDocumentKey]!,
            subtitle: 'Uploaded: $fileName',
          );

          if (!mounted) return;

          setState(() {
            _isLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Document uploaded successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return true to trigger reload
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload document: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveDocumentToVault({required String title, required String subtitle}) async {
    final prefs = await SharedPreferences.getInstance();
    final String? docsJson = prefs.getString('digivault_documents');
    List<dynamic> documents = [];
    
    if (docsJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(docsJson);
        documents = decoded;
      } catch (_) {}
    }

    // Deduplicate: Remove previous entry with same title to prevent multiple copies
    documents.removeWhere((item) => (item['title'] ?? '').toString().toLowerCase() == title.toLowerCase());

    // Add updated document
    documents.insert(0, {
      'title': title,
      'subtitle': subtitle,
      'status': 'Verified',
      'icon': Icons.file_present_outlined.codePoint,
    });

    await prefs.setString('digivault_documents', jsonEncode(documents));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = _getDocumentOptions(l10n);

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Document',
              style: TextStyle(
                color: _textDark,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'DIGIVAULT',
              style: TextStyle(
                color: _textMid,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: _textMid),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _softPeach,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _brown,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.verified_user_outlined, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MINISTRY OF TRIBAL AFFAIRS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: _brown,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Scholarship Document Verification',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _textMid,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8DF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '2024-\n25',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _brown,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Select Document Dropdown
                  const Text(
                    'Select Document',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _borderColor),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDocumentKey,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down, color: _textDark),
                        style: const TextStyle(
                          color: _textDark,
                          fontSize: 15,
                        ),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedDocumentKey = newValue;
                            });
                            final docTitle = options[newValue] ?? newValue;
                            _checkDocumentValidation(docTitle);
                          }
                        },
                        items: options.entries.map<DropdownMenuItem<String>>((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  // Validation alert if document already in vault
                  if (_selectedDocValidation != null && _selectedDocValidation!.isAlreadyFetched) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.info_outline, size: 16, color: Color(0xFF1D4ED8)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Document Already in DigiVault',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF1E40AF)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'A verified record (${_selectedDocValidation!.certificateNumber}) is already active. Fetching again will replace it with the latest record.',
                                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF2563EB)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Choose Source Section
                  const Text(
                    'Choose Source',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildSourceOption(
                    value: 'digilocker',
                    title: 'DigiLocker',
                    subtitle: 'Fetch official document instantly',
                    icon: Icons.security_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildSourceOption(
                    value: 'upload',
                    title: 'Upload',
                    subtitle: 'Upload from your device',
                    icon: Icons.upload_file_outlined,
                  ),

                  const SizedBox(height: 100), // Spacing for button
                ],
              ),
            ),
            
            // Continue Button (Fixed at Bottom)
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () => _handleContinue(options),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _brown,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 20),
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

  Widget _buildSourceOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedSource == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSource = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? _softPeach : _cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? _brown : _borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? _brown : _softPeach,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : _brown,
                size: 24,
              ),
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
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _textMid,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _brown : _textLight.withValues(alpha: 0.5),
                  width: isSelected ? 6 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
