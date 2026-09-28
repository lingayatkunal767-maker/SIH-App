import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sih_app/core/providers/locale_provider.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/auth/views/eligibility_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    // Map locales to human readable strings
    final Map<String, String> languages = {
      'en': 'English',
      'hi': 'हिंदी (Hindi)',
      'mr': 'मराठी (Marathi)',
      'ta': 'தமிழ் (Tamil)',
      'te': 'తెలుగు (Telugu)',
    };

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // Profile Avatar
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8DF),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'K',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D3F2E),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kunal',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '+91 98765 43210',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF757575),
              ),
            ),
            const SizedBox(height: 40),

            // Settings Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n?.navProfile ?? 'Settings',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF212121),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Language Selector
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: ListTile(
                leading: const Icon(Icons.language, color: Color(0xFF6D4C41)),
                title: Text(
                  languages[localeProvider.locale?.languageCode ?? 'en'] ?? 'Language',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: DropdownButton<String>(
                  value: localeProvider.locale?.languageCode ?? 'en',
                  underline: const SizedBox(),
                  icon: const Icon(Icons.expand_more, color: Color(0xFF6D4C41)),
                  items: L10n.all.map((locale) {
                    final langCode = locale.languageCode;
                    return DropdownMenuItem(
                      value: langCode,
                      child: Text(
                        languages[langCode] ?? langCode,
                        style: const TextStyle(fontSize: 14),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newLang) {
                    if (newLang != null) {
                      localeProvider.setLocale(Locale(newLang));
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Logout Button
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const EligibilityScreen()),
                    (route) => false,
                  );
                },
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Logout', // Can be localized later
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
