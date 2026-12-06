import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sih_app/core/providers/locale_provider.dart';
import 'package:sih_app/features/auth/views/login_screen.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, l10n),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.preferencesSupportLabel ?? 'PREFERENCES & SUPPORT',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Color(0xFF4B2127),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n?.settingsLabel ?? 'Settings',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF36151C),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n?.settingsDescLong ?? 'Manage your app language, notifications, and support.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF36151C),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildPreferencesCard(context, l10n),
                    const SizedBox(height: 32),
                    Text(
                      l10n?.sessionLabel ?? 'SESSION',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Color(0xFF4B2127),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSessionCard(context, l10n),
                    const SizedBox(height: 40),
                    _buildFooter(l10n),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations? l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF4B2127)),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.settingsLabel ?? 'Settings',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF36151C),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n?.ministryOfTribalAffairsSubtitle ?? 'MINISTRY OF TRIBAL AFFAIRS',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          color: Color(0xFF4B2127),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE5D5D8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Center(
              child: Text('R', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4B2127))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard(BuildContext context, AppLocalizations? l10n) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final Map<String, String> languages = {
      'en': 'English',
      'hi': 'हिंदी (Hindi)',
      'mr': 'मराठी (Marathi)',
      'ta': 'தமிழ் (Tamil)',
      'te': 'తెలుగు (Telugu)',
    };
    final currentLangLabel = languages[localeProvider.locale?.languageCode ?? 'en'] ?? 'English';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSettingsItem(
            icon: Icons.translate,
            title: l10n?.languageLabel ?? 'Language',
            subtitle: l10n?.regionalDisplayPref ?? 'Regional display preference',
            trailingWidget: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFBE9EB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                currentLangLabel,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4B2127),
                ),
              ),
            ),
            onTap: () => _showLanguageBottomSheet(context, l10n, languages),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildSettingsItem(
            icon: Icons.security,
            title: l10n?.privacyLabel ?? 'Privacy',
            subtitle: l10n?.dataPermissions ?? 'Data & Permissions',
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildSettingsItem(
            icon: Icons.support_agent,
            title: l10n?.helpSupportLabel ?? 'Help & Support',
            subtitle: l10n?.askJagoFaqs ?? 'Ask JAGO & FAQs',
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildSettingsItem(
            icon: Icons.info_outline,
            title: l10n?.aboutLabel ?? 'About',
            subtitle: l10n?.unifiedPortal ?? 'Unified Scholarship Portal',
            trailingWidget: Text(
              l10n?.v240Mota ?? 'v2.4.0 (MoTA)',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF757575),
              ),
            ),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, AppLocalizations? l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildSettingsItem(
        icon: Icons.logout,
        iconColor: const Color(0xFFD32F2F),
        iconBgColor: const Color(0xFFFCE4EC),
        title: l10n?.logOutLabel ?? 'Log Out',
        titleColor: const Color(0xFFD32F2F),
        subtitle: l10n?.signOutSession ?? 'Sign out of scholarship session',
        isLast: true,
        onTap: () async {
          // Show confirmation dialog before logging out
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Log Out?', style: TextStyle(fontWeight: FontWeight.bold)),
              content: const Text('Are you sure you want to sign out of your scholarship session?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFFD32F2F)),
                  child: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
          if (confirm == true && context.mounted) {
            GlobalJagoFab.hide();
            SupabaseService.logout();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          }
        },
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailingWidget,
    Color iconColor = const Color(0xFF4B2127),
    Color iconBgColor = const Color(0xFFFBE9EB),
    Color titleColor = const Color(0xFF36151C),
    bool isLast = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: isLast ? 24 : 20,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (trailingWidget != null) ...[
              trailingWidget,
              const SizedBox(width: 8),
            ],
            const Icon(Icons.chevron_right, size: 20, color: Color(0xFFD4D4D4)),
          ],
        ),
      ),
    );
  }

  void _showLanguageBottomSheet(BuildContext context, AppLocalizations? l10n, Map<String, String> languages) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.languageLabel ?? 'Language',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF36151C),
                  ),
                ),
                const SizedBox(height: 24),
                ...L10n.all.map((locale) {
                  final langCode = locale.languageCode;
                  final isSelected = localeProvider.locale?.languageCode == langCode;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      languages[langCode] ?? langCode,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? const Color(0xFF4B2127) : const Color(0xFF36151C),
                      ),
                    ),
                    trailing: isSelected ? const Icon(Icons.check, color: Color(0xFF4B2127)) : null,
                    onTap: () {
                      localeProvider.setLocale(Locale(langCode));
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooter(AppLocalizations? l10n) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.verified_user_outlined, size: 14, color: Color(0xFF4B2127)),
            const SizedBox(width: 8),
            Text(
              l10n?.securedPortal ?? 'SECURED NATIONAL TRIBAL SCHOLARSHIP PORTAL',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Color(0xFF4B2127),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n?.motaGovIndia ?? 'Ministry of Tribal Affairs • Government of India',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF757575),
          ),
        ),
      ],
    );
  }
}
