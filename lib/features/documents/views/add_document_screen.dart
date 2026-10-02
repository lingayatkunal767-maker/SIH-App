import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/home/views/home_screen.dart';

class AddDocumentScreen extends StatefulWidget {
  const AddDocumentScreen({super.key});

  @override
  State<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends State<AddDocumentScreen> {
  static const Color _primaryRed = Color(0xFF7A3E48);
  static const Color _bgColor = Color(0xFFFFF5F6);
  static const Color _cardBg = Colors.white;
  static const Color _softPink = Color(0xFFFBE9EB);
  static const Color _borderColor = Color(0xFFE5D5D8);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF7A5C61);

  String _selectedDocumentKey = 'docAadhar';
  String _selectedSource = 'digilocker';
  bool _isLoading = false;

  Map<String, String> _getDocumentOptions(AppLocalizations? l10n) {
    return {
      'docAadhar': l10n?.docAadhar ?? 'Aadhaar Card',
      'docRationCard': l10n?.docRationCard ?? 'Ration Card',
      'doc10thMarksheet': l10n?.doc10thMarksheet ?? '10th Marksheet',
      'doc12thMarksheet': l10n?.doc12thMarksheet ?? '12th Marksheet',
      'docCasteValidity': l10n?.docCasteValidity ?? 'Caste Validity',
    };
  }

  Future<void> _handleContinue(Map<String, String> options) async {
    if (_selectedSource == 'upload') {
      await _pickDocument(options);
    } else if (_selectedSource == 'digilocker') {
      setState(() {
        _isLoading = true;
      });
      await Future.delayed(const Duration(seconds: 2)); // Simulating API call
      if (mounted) {
        await _saveDocumentToVault(
          title: options[_selectedDocumentKey]!,
          subtitle: 'Verified via DigiLocker',
        );
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document fetched successfully from DigiLocker!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } else if (_selectedSource == 'digivault') {
      setState(() {
        _isLoading = true;
      });
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        await _saveDocumentToVault(
          title: options[_selectedDocumentKey]!,
          subtitle: 'Used from DigiVault',
        );
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document successfully linked from DigiVault!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _pickDocument(Map<String, String> options) async {
    try {
      final result = await FilePicker.pickFile(
        type: FileType.any,
      );

      if (result != null) {
        setState(() {
          _isLoading = true;
        });

        // Simulate upload processing time
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          final fileName = result.name;
          
          await _saveDocumentToVault(
            title: options[_selectedDocumentKey]!,
            subtitle: 'Uploaded: $fileName',
          );

          setState(() {
            _isLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Document uploaded successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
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
      documents = jsonDecode(docsJson);
    }

    documents.add({
      'title': title,
      'subtitle': subtitle,
      'status': 'Verified',
      'icon': Icons.description_outlined.codePoint,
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
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryRed),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Icon(Icons.school, color: _primaryRed, size: 28), // Emblem placeholder
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DIGIVAULT',
                    style: TextStyle(
                      color: _primaryRed,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Add Document',
                    style: TextStyle(
                      color: _textDark,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: _primaryRed),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0, left: 8.0),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: _primaryRed,
              child: const Icon(Icons.person_outline, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _softPink,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _borderColor),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _primaryRed,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.account_balance, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MINISTRY OF TRIBAL AFFAIRS',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Scholarship Document Veri...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: _textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            '2024–25',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _primaryRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Select Document Section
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
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _borderColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedDocumentKey,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down, color: _primaryRed),
                          style: const TextStyle(
                            color: _textDark,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedDocumentKey = newValue;
                              });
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
                    const SizedBox(height: 32),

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
                      subtitle: 'Fetch official document',
                      icon: Icons.cloud_download_outlined,
                      onTap: () {
                        if (!_isLoading) {
                          setState(() => _selectedSource = 'digilocker');
                          _handleContinue(options);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildSourceOption(
                      value: 'upload',
                      title: 'Upload',
                      subtitle: 'Upload from phone',
                      icon: Icons.upload_file_outlined,
                      onTap: () {
                        if (!_isLoading) {
                          setState(() => _selectedSource = 'upload');
                          _handleContinue(options);
                        }
                      },
                    ),
                    
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 32.0),
                        child: Center(
                          child: CircularProgressIndicator(color: _primaryRed),
                        ),
                      ),
                    
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: _primaryRed,
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
        currentIndex: 2, // DigiVault tab selected
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.description_outlined), label: 'Applications'),
          BottomNavigationBarItem(icon: Icon(Icons.folder_open), label: 'DigiVault'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Payments'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildSourceOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isSelected = _selectedSource == value;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? _softPink : _cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? _primaryRed : _borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? _bgColor : _softPink,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: _primaryRed,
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
                      fontSize: 13,
                      color: _textMid,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _primaryRed : Colors.grey.shade400,
                  width: isSelected ? 7 : 2,
                ),
                color: isSelected ? Colors.white : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
