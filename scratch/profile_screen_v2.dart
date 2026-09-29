import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sih_app/core/providers/locale_provider.dart';
import 'package:sih_app/features/auth/views/eligibility_screen.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDFBF7);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(l10n),
              const SizedBox(height: 24),
              _buildProfileCard(l10n),
              const SizedBox(height: 24),
              _buildProfileInformationHeader(l10n),
              const SizedBox(height: 12),
              _buildProfileInformationCard(l10n),
              const SizedBox(height: 24),
              _buildMenuItems(context, l10n),
              const SizedBox(height: 40),
              _buildFooter(l10n),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations? l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.motaStScholarship ?? 'MOTA ST SCHOLARSHIP',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFF5D3F2E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n?.navProfile ?? 'Profile',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1E1E),
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Color(0xFF1E1E1E)),
              onPressed: () {},
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFD6E2EB),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Center(
                child: Text('R', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D3F2E))),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildProfileCard(AppLocalizations? l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6E2EB),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text('R', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF5D3F2E))),
                ),
              ),
              Positioned(
                bottom: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle, color: Color(0xFF12B76A), size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rahul Gavit',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1E1E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n?.motaRegisteredScholar ?? 'MOTA\nREGISTERED\nSCHOLAR',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    height: 1.2,
                    color: Color(0xFF5D3F2E),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 14, color: Color(0xFF757575)),
                    const SizedBox(width: 4),
                    const Text(
                      '+91 98765 43210',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4A4A4A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildVerifiedPill(l10n, size: 'small'),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildProfileInformationHeader(AppLocalizations? l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.profileInformation ?? 'Profile Information',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n?.verifiedViaDigiLocker ?? 'Verified via DigiLocker & State Portal',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF757575),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.shield_outlined, size: 14, color: Color(0xFF2E7D32)),
              const SizedBox(width: 4),
              Text(
                l10n?.certified100 ?? '100% Certified',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildProfileInformationCard(AppLocalizations? l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          _buildInfoRow(
            l10n?.fullName ?? 'FULL NAME',
            'Rahul\nGavit',
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            l10n?.dateOfBirth ?? 'DATE OF BIRTH',
            '14 Aug 2005',
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            l10n?.educationLabel ?? 'EDUCATION',
            l10n?.class12Text ?? 'Class 12\n(Higher\nSecondary)',
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            l10n?.institutionLabel ?? 'INSTITUTION',
            l10n?.govtTribalSchool ?? 'Govt.\nTribal\nHigher\nSecondary\nSchool',
            l10n,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, AppLocalizations? l10n, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        bottom: isLast ? 24 : 20,
        left: 20,
        right: 20,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: Color(0xFF757575),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E1E1E),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          _buildVerifiedPill(l10n),
        ],
      ),
    );
  }

  Widget _buildVerifiedPill(AppLocalizations? l10n, {String size = 'normal'}) {
    double px = size == 'small' ? 6 : 10;
    double py = size == 'small' ? 2 : 6;
    double fs = size == 'small' ? 9 : 11;
    double isz = size == 'small' ? 10 : 14;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: px, vertical: py),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: isz, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 4),
          Text(
            l10n?.verifiedBadge ?? 'Verified',
            style: TextStyle(
              fontSize: fs,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2E7D32),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItems(BuildContext context, AppLocalizations? l10n) {
    return Column(
      children: [
        _buildMenuItem(
          icon: Icons.people_outline,
          title: l10n?.familyScholarship ?? 'Family Scholarship',
          subtitle: l10n?.familyScholarshipDesc ?? 'View scholarships in your family',
        ),
        const SizedBox(height: 8),
        _buildMenuItem(
          icon: Icons.verified_user_outlined,
          title: l10n?.trustVerification ?? 'Trust & Verification',
          subtitle: l10n?.trustVerificationDesc ?? 'View verification status',
        ),
        const SizedBox(height: 8),
        _buildMenuItem(
          icon: Icons.notifications_none_outlined,
          title: l10n?.notificationsSettings ?? 'Notifications',
          subtitle: l10n?.notificationsSettingsDesc ?? 'Scholarship alerts and updates',
        ),
        const SizedBox(height: 8),
        _buildMenuItem(
          icon: Icons.settings_outlined,
          title: l10n?.settingsLabel ?? 'Settings',
          subtitle: l10n?.settingsDesc ?? 'App preferences',
          onTap: () => _showSettingsBottomSheet(context, l10n),
        ),
      ],
    );
  }

  void _showSettingsBottomSheet(BuildContext context, AppLocalizations? l10n) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final Map<String, String> languages = {
      'en': 'English',
      'hi': 'हिंदी (Hindi)',
      'mr': 'मराठी (Marathi)',
      'ta': 'தமிழ் (Tamil)',
      'te': 'తెలుగు (Telugu)',
    };

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.settingsLabel ?? 'Settings',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.language, color: Color(0xFF5D3F2E)),
                      title: Text(
                        languages[localeProvider.locale?.languageCode ?? 'en'] ?? 'Language',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: DropdownButton<String>(
                        value: localeProvider.locale?.languageCode ?? 'en',
                        underline: const SizedBox(),
                        icon: const Icon(Icons.expand_more, color: Color(0xFF5D3F2E)),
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
                            setSheetState(() {});
                          }
                        },
                      ),
                    ),
                    const Divider(height: 32),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const EligibilityScreen()),
                          (route) => false,
                        );
                      },
                      leading: const Icon(Icons.logout, color: Colors.redAccent),
                      title: const Text(
                        'Logout',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF4ED),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF5D3F2E)),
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
                      color: Color(0xFF1E1E1E),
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
            const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(AppLocalizations? l10n) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.account_balance, size: 14, color: Color(0xFF5D3F2E)),
          const SizedBox(width: 8),
          Text(
            l10n?.ministryOfTribalAffairs ?? 'MINISTRY OF TRIBAL AFFAIRS • GOVT OF INDIA',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: Color(0xFF5D3F2E),
            ),
          ),
        ],
      ),
    );
  }
}
