import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/home/views/home_screen.dart';
import 'package:sih_app/features/profile/views/create_profile_screen.dart';
import 'package:sih_app/features/verification/widgets/digilocker_auth_sheet.dart';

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
  const DocumentProvisioningScreen({super.key});

  @override
  State<DocumentProvisioningScreen> createState() => _DocumentProvisioningScreenState();
}

class _DocumentProvisioningScreenState extends State<DocumentProvisioningScreen> {
  String _selectedDocumentKey = 'docAadhar';
  final List<UploadedDoc> _uploadedDocs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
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
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All documents saved to DigiVault permanently!'), backgroundColor: Color(0xFF7A3E48)),
      );
    }
  }

  Map<String, String> _getDocumentOptions(AppLocalizations? l10n) {
    return {
      'docAadhar': l10n?.docAadhar ?? 'Aadhaar Card',
      'docRationCard': l10n?.docRationCard ?? 'Ration Card',
      'doc10thMarksheet': l10n?.doc10thMarksheet ?? '10th Marksheet',
      'doc12thMarksheet': l10n?.doc12thMarksheet ?? '12th Marksheet',
      'docCasteValidity': l10n?.docCasteValidity ?? 'Caste Validity',
    };
  }

  Future<void> _pickDocument(bool isDigilocker) async {
    final l10n = AppLocalizations.of(context);
    final options = _getDocumentOptions(l10n);
    final docName = options[_selectedDocumentKey] ?? 'Document';

    if (isDigilocker) {
      DigiLockerAuthSheet.show(
        context,
        specificCategory: docName,
        onVerificationComplete: (verifiedDocs) {
          if (mounted) {
            setState(() {
              _uploadedDocs.add(UploadedDoc(
                title: docName,
                source: l10n?.digilockerPreferred ?? 'DigiLocker',
                status: 'Verified',
                path: 'digilocker://$docName',
              ));
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$docName authenticated via DigiLocker!'),
                backgroundColor: const Color(0xFF2E7D32),
              ),
            );
          }
        },
      );
      return;
    }

    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        setState(() {
          _isLoading = true;
        });
        
        // Simulate network processing delay
        await Future.delayed(const Duration(seconds: 1));
        
        if (mounted) {
          setState(() {
            _uploadedDocs.add(UploadedDoc(
              title: docName,
              source: l10n?.mobileDrivePreferred ?? 'Mobile Drive',
              status: l10n?.readyLabel ?? 'Ready',
              path: image.path,
            ));
            _isLoading = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$docName added successfully!'), backgroundColor: const Color(0xFF2E7D32)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Failed to add document: $e'), backgroundColor: const Color(0xFFD32F2F)),
        );
      }
    }
  }

  void _removeDoc(int index) {
    setState(() {
      _uploadedDocs.removeAt(index);
    });
  }

  Widget _buildTopSection(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.security, size: 14, color: Color(0xFF7A3E48)),
            const SizedBox(width: 6),
            Text(
              l10n?.nationalTribalScholarshipPortal ?? 'NATIONAL TRIBAL SCHOLARSHIP PORTAL',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFF7A3E48),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n?.addDocuments ?? 'Add Documents',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF7A3E48),
            fontFamily: 'serif',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n?.collectAndStoreDocs ?? 'Collect and store your scholarship documents in one place.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionCard(AppLocalizations? l10n) {
    final options = _getDocumentOptions(l10n);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      l10n?.selectDocument ?? 'Select Document',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF36151C),
                      ),
                    ),
                    const Text(
                      ' *',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7A3E48),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE9EB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedDocumentKey,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF7A3E48)),
                      dropdownColor: const Color(0xFFFFF5F6),
                      style: const TextStyle(
                        color: Color(0xFF36151C),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      onChanged: (value) {
                        if (value != null) setState(() => _selectedDocumentKey = value);
                      },
                      items: options.entries
                          .map((entry) => DropdownMenuItem(value: entry.key, child: Text(entry.value)))
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFFBE9EB),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.targetDocument ?? 'TARGET DOCUMENT',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        color: Color(0xFF7A3E48),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7A3E48),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            options[_selectedDocumentKey]!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n?.selectTrustedMethod ?? 'Select a trusted method to import this credential:',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF36151C),
                  ),
                ),
                const SizedBox(height: 12),
                
                if (_isLoading)
                  const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator(color: Color(0xFF7A3E48))))
                else ...[
                  _buildMethodOption(
                    icon: Icons.security,
                    title: l10n?.digilockerPreferred ?? 'DigiLocker',
                    badge: l10n?.preferred ?? 'Preferred',
                    subtitle: l10n?.fetchOfficialRecord ?? 'Fetch official record',
                    onTap: () => _pickDocument(true),
                  ),
                  const SizedBox(height: 8),
                  _buildMethodOption(
                    icon: Icons.upload_file,
                    title: l10n?.uploadPdfPng ?? 'Upload (PNG/PDF)',
                    subtitle: l10n?.uploadPhoneFile ?? 'Phone file or photo',
                    onTap: () => _pickDocument(false),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodOption({
    required IconData icon,
    required String title,
    String? badge,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFBE9EB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF7A3E48)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF36151C),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBE9EB),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF7A3E48),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.add_circle_outline, color: Color(0xFF7A3E48), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedDocsSection(AppLocalizations? l10n) {
    if (_uploadedDocs.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${l10n?.uploadedDocuments ?? 'Uploaded Documents'} (${_uploadedDocs.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF36151C),
              ),
            ),
            Text(
              l10n?.allVerified ?? 'ALL VERIFIED',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: Color(0xFF7A3E48),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._uploadedDocs.asMap().entries.map((entry) {
          int index = entry.key;
          UploadedDoc doc = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: _buildDocItem(
              title: doc.title,
              source: doc.source,
              status: doc.status,
              onDelete: () => _removeDoc(index),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildDocItem({
    required String title,
    required String source,
    required String status,
    required VoidCallback onDelete,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF36151C),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBE9EB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          source,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7A3E48),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Color(0xFF7A3E48), size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    
    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar matching create_profile
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => const CreateProfileScreen()),
                        );
                      }
                    },
                    child: const Icon(Icons.arrow_back, color: Color(0xFF7A3E48)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7A3E48),
                          ),
                        ),
                        Text(
                          l10n?.govtOfIndia ?? 'Government of India',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          l10n?.scholarIdentity ?? 'Scholar Identity',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF36151C),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFBE9EB),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 22,
                      height: 22,
                      color: const Color(0xFF36151C),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopSection(l10n),
                    const SizedBox(height: 24),
                    _buildSelectionCard(l10n),
                    const SizedBox(height: 32),
                    _buildUploadedDocsSection(l10n),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: themeBg,
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _uploadedDocs.isNotEmpty ? _saveDocsPermanently : null,
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: Text(
                        l10n?.storeInDigiVault ?? 'Store in DigiVault',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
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
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const HomeScreen()),
                          (Route<dynamic> route) => false,
                        );
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFFBE9EB),
                        foregroundColor: const Color(0xFF7A3E48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n?.nextButton ?? 'Next',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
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
}
