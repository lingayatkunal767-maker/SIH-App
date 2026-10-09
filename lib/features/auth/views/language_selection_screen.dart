import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/locale_provider.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'login_screen.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  @override
  void initState() {
    super.initState();
    GlobalJagoFab.hide();
  }

  final List<Map<String, String>> _mainLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'hi', 'name': 'हिंदी'},
    {'code': 'mr', 'name': 'मराठी'},
  ];

  final List<Map<String, String>> _otherLanguages = [
    {'code': 'ta', 'name': 'தமிழ் (Tamil)'},
    {'code': 'te', 'name': 'తెలుగు (Telugu)'},
    // Add more here later
  ];

  void _onLanguageSelected(String code) {
    final provider = Provider.of<LocaleProvider>(context, listen: false);
    provider.setLocale(Locale(code));
  }

  void _onContinue() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLocaleCode = Provider.of<LocaleProvider>(context).locale?.languageCode ?? 'en';
    final l10n = AppLocalizations.of(context);
    final isOtherSelected = _otherLanguages.any((lang) => lang['code'] == currentLocaleCode);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    // HEADER SECTION (Dark Maroon Gradient with rounded bottom)
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF5E2B35),
                            Color(0xFF481E27),
                            Color(0xFF36151C),
                          ],
                        ),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: Column(
                          children: [
                            const SizedBox(height: 12),
                            
                            // Top Pill (MOTA DHRITI PORTAL)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.account_balance,
                                    color: Colors.white.withValues(alpha: 0.9),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'MOTA • DHRITI PORTAL',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.2,
                                      color: Colors.white.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 18),
                            
                            // App Logo Box
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF5F6),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.asset(
                                    'assets/images/app_logo.png',
                                    width: 76,
                                    height: 76,
                                    fit: BoxFit.cover,
                                    color: const Color(0xFF5E2B35),
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 14),
                            
                            // Title Text
                            Text(
                              l10n?.chooseLanguage ?? 'Choose Your Language',
                              style: const TextStyle(
                                fontFamily: 'serif',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    
                    // BOTTOM SECTION (Languages and Button)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 4),
                            // Main Languages
                            ..._mainLanguages.map((lang) {
                              final isSelected = currentLocaleCode == lang['code'];
                              return _buildLanguageOption(
                                title: lang['name']!,
                                isSelected: isSelected,
                                onTap: () => _onLanguageSelected(lang['code']!),
                              );
                            }),
                            
                            // Dropdown for "Other Languages"
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                              decoration: BoxDecoration(
                                color: isOtherSelected ? const Color(0xFFFFF5F6) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isOtherSelected ? const Color(0xFF5E2B35) : Colors.grey.shade300,
                                  width: isOtherSelected ? 2 : 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  hint: Text(
                                    l10n?.other ?? 'Other Languages', 
                                    style: TextStyle(
                                      fontSize: 16, 
                                      fontWeight: FontWeight.w500,
                                      color: isOtherSelected ? const Color(0xFF5E2B35) : const Color(0xFF36151C),
                                    ),
                                  ),
                                  value: isOtherSelected ? currentLocaleCode : null,
                                  dropdownColor: Colors.white,
                                  icon: Icon(
                                    Icons.arrow_drop_down, 
                                    color: isOtherSelected ? const Color(0xFF5E2B35) : const Color(0xFF36151C),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 16, 
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF36151C),
                                  ),
                                  selectedItemBuilder: (BuildContext context) {
                                    return _otherLanguages.map<Widget>((lang) {
                                      return Container(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          lang['name']!,
                                          style: TextStyle(
                                            color: isOtherSelected ? const Color(0xFF5E2B35) : const Color(0xFF36151C), 
                                            fontSize: 16, 
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      );
                                    }).toList();
                                  },
                                  items: _otherLanguages.map((lang) {
                                    return DropdownMenuItem<String>(
                                      value: lang['code'],
                                      child: Text(lang['name']!),
                                    );
                                  }).toList(),
                                  onChanged: (String? newCode) {
                                    if (newCode != null) _onLanguageSelected(newCode);
                                  },
                                ),
                              ),
                            ),
                            
                            const Spacer(),
                            
                            // Continue Button
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _onContinue,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF5E2B35),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  l10n?.continueButton ?? 'Continue',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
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
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF5F6) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF5E2B35) : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF5E2B35) : const Color(0xFF36151C),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? const Color(0xFF5E2B35) : Colors.transparent,
                border: Border.all(
                  color: isSelected ? const Color(0xFF5E2B35) : Colors.grey.shade400,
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
