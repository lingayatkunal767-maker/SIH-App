import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/locale_provider.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'login_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  final List<Map<String, String>> _mainLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'hi', 'name': 'हिंदी'},
    {'code': 'mr', 'name': 'मराठी'},
  ];

  final List<Map<String, String>> _otherLanguages = [
    {'code': 'ta', 'name': 'தமிழ் (Tamil)'},
    {'code': 'te', 'name': 'తెలుగు (Telugu)'},
    // Can add more here later like Gujarati, Bengali, etc.
  ];

  void _onLanguageSelected(String code) {
    // Instantly update global provider to change UI language immediately
    final provider = Provider.of<LocaleProvider>(context, listen: false);
    provider.setLocale(Locale(code));
  }

  void _showOtherLanguagesModal(String currentLocaleCode) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)?.other ?? 'Other Languages',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3E2723),
                ),
              ),
              const SizedBox(height: 16),
              ..._otherLanguages.map((lang) {
                final isSelected = currentLocaleCode == lang['code'];
                return ListTile(
                  title: Text(
                    lang['name']!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? const Color(0xFF5D3F2E) : Colors.black87,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Color(0xFF5D3F2E))
                      : null,
                  onTap: () {
                    _onLanguageSelected(lang['code']!);
                    Navigator.pop(context); // Close the bottom sheet
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  void _onContinue() {
    // Navigate to next screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to current locale to know which one is selected globally
    final currentLocaleCode = Provider.of<LocaleProvider>(context).locale?.languageCode ?? 'en';
    final l10n = AppLocalizations.of(context);
    
    // Check if the current locale belongs to the "Other" category
    final isOtherSelected = _otherLanguages.any((lang) => lang['code'] == currentLocaleCode);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8DF), // Soft beige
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
              const SizedBox(height: 16),
              
              // Ministry Text
              Text(
                l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Color(0xFF756A63),
                ),
              ),
              const SizedBox(height: 32),
              
              // Title
              Text(
                l10n?.chooseLanguage ?? 'Choose Your Language',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3E2723),
                ),
              ),
              const SizedBox(height: 8),
              
              // Subtitle
              Text(
                l10n?.selectPreferredLanguage ?? 'Select your preferred language',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF756A63),
                ),
              ),
              const SizedBox(height: 48),
              
              // Language List
              Expanded(
                child: ListView(
                  children: [
                    // Main Languages
                    ..._mainLanguages.map((lang) {
                      final isSelected = currentLocaleCode == lang['code'];
                      return _buildLanguageOption(
                        title: lang['name']!,
                        isSelected: isSelected,
                        onTap: () => _onLanguageSelected(lang['code']!),
                      );
                    }).toList(),
                    
                    // "Other" Option
                    _buildLanguageOption(
                      title: l10n?.other ?? 'Other',
                      isSelected: isOtherSelected,
                      onTap: () => _showOtherLanguagesModal(currentLocaleCode),
                    ),
                  ],
                ),
              ),
              
              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D4C41),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n?.continueButton ?? 'Continue',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3E8DF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF5D3F2E) : const Color(0xFFE0E0E0),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: const Color(0xFF3E2723),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? const Color(0xFF5D3F2E) : Colors.transparent,
                border: Border.all(
                  color: isSelected ? const Color(0xFF5D3F2E) : const Color(0xFFBDBDBD),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
