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
  String? _uploadedImagePath;

  @override
  void initState() {
    super.initState();
    _checkExistingDoc();
  }

  Future<void> _checkExistingDoc() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> docs = prefs.getStringList('digivault_docs') ?? [];
    if (docs.isNotEmpty) {
      setState(() {
        _uploadedImagePath = docs.last;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);
      
      if (image != null) {
        setState(() {
          _isLoading = true;
        });
        
        // Simulate network/upload delay
        await Future.delayed(const Duration(seconds: 2));
        
        final prefs = await SharedPreferences.getInstance();
        List<String> docs = prefs.getStringList('digivault_docs') ?? [];
        docs.add(image.path);
        await prefs.setStringList('digivault_docs', docs);

        if (mounted) {
          setState(() {
            _uploadedImagePath = image.path;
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

  void _removeDoc() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> docs = prefs.getStringList('digivault_docs') ?? [];
    if (docs.isNotEmpty && _uploadedImagePath != null) {
      docs.removeLast();
      await prefs.setStringList('digivault_docs', docs);
    }
    setState(() {
      _uploadedImagePath = null;
    });
  }

  Widget _buildUnverifiedView(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Please select the source of your document. You can upload directly from your device or fetch a verified copy from DigiLocker.',
          style: TextStyle(fontSize: 14, color: Color(0xFF757575), height: 1.5),
        ),
        const SizedBox(height: 32),
        
        // Upload from Device Card
        GestureDetector(
          onTap: () => _pickImage(ImageSource.gallery),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7F0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.cloud_upload_outlined, color: Color(0xFF5D3F2E), size: 32),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Upload from Mobile Drive',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1E1E),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'JPG, PNG, or PDF formats supported',
                  style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
                ),
              ],
            ),
          ),
        ),
        
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24.0),
          child: Row(
            children: [
              Expanded(child: Divider(color: Color(0xFFE0E0E0))),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('OR', style: TextStyle(color: Color(0xFF9E9E9E), fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              Expanded(child: Divider(color: Color(0xFFE0E0E0))),
            ],
          ),
        ),
        
        // Fetch from DigiLocker Card
        GestureDetector(
          onTap: () => _pickImage(ImageSource.gallery), // Simulating DigiLocker open
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5D3F2E), Color(0xFF4A3224)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5D3F2E).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.security, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.verifyThroughDigilocker?.replaceAll('\n', ' ') ?? 'Verify through DigiLocker',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n?.fetchCertDigilocker ?? 'Fetch official certificate instantly',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedView(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC8E6C9)),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.verifiedBadge ?? 'Verified Successfully',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Your ST Caste Certificate is valid',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        // Document Preview
        const Text(
          'Uploaded Document',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E1E1E),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
            image: _uploadedImagePath != null
                ? DecorationImage(
                    image: FileImage(File(_uploadedImagePath!)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: _uploadedImagePath == null
              ? const Center(child: Icon(Icons.broken_image, color: Colors.grey, size: 48))
              : null,
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: _removeDoc,
            icon: const Icon(Icons.replay, color: Color(0xFF5D3F2E), size: 20),
            label: const Text(
              'Change Document',
              style: TextStyle(
                color: Color(0xFF5D3F2E),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDFBF7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E1E1E)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF5D3F2E)),
                  SizedBox(height: 16),
                  Text('Uploading and Verifying...', style: TextStyle(color: Color(0xFF757575), fontWeight: FontWeight.w500)),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.verifyYourIdentity ?? 'Verify Your Identity',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1E1E),
                              fontFamily: 'serif',
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          if (_uploadedImagePath == null)
                            _buildUnverifiedView(l10n)
                          else
                            _buildVerifiedView(l10n),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _uploadedImagePath != null
                          ? () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (context) => const CreateProfileScreen()),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6D4C41),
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
                ),
              ],
            ),
      ),
    );
  }
}
