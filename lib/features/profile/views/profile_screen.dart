import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sih_app/core/providers/locale_provider.dart';
import 'package:sih_app/features/auth/views/eligibility_screen.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/profile/views/family_scholarships_screen.dart';
import 'package:sih_app/features/profile/views/verification_status_screen.dart';
import 'package:sih_app/features/profile/views/notifications_screen.dart';
import 'package:sih_app/features/profile/views/settings_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/student.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  StudentModel? _student;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final s = await SupabaseService.fetchStudent();
      if (mounted) {
        setState(() {
          _student = s;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
              child: Center(
                child: Text(_student?.initials ?? 'R', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D3F2E))),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildProfileCard(AppLocalizations? l10n) {
    final name = _student?.fullName ?? 'Rahul Gavit';
    final initial = _student?.initials ?? 'R';
    final phone = _student?.phone ?? '+91 98765 43210';
    final category = _student?.tribeCommunity ?? 'Bhil/Gavit';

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
                child: Center(
                  child: Text(initial, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF5D3F2E))),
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
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1E1E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _student?.isPvtg == true ? 'PVTG REGISTERED\nSCHOLAR' : (l10n?.motaRegisteredScholar ?? 'MOTA\nREGISTERED\nSCHOLAR'),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    height: 1.2,
                    color: Color(0xFF5D3F2E),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Icon(Icons.phone_outlined, size: 14, color: Color(0xFF757575)),
                    const SizedBox(width: 4),
                    Text(
                      phone,
                      style: const TextStyle(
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
    final fullName = _student?.fullName ?? 'Rahul Gavit';
    final dob = _student?.dob != null
        ? '${_student!.dob!.day} ${_student!.dob!.month} ${_student!.dob!.year}'
        : '14 Aug 2005';
    final education = _student?.currentClassOrDegree ?? 'Class 12 (Higher Secondary)';
    final tribe = _student?.tribeCommunity ?? 'Bhil/Gavit';
    final apaarId = _student?.apaarId ?? 'AP-9921-2024';
    final state = _student?.domicileState ?? 'Maharashtra';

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
            fullName,
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            'APAAR ID',
            apaarId,
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            'TRIBE / COMMUNITY',
            tribe,
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            l10n?.dateOfBirth ?? 'DATE OF BIRTH',
            dob,
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            l10n?.educationLabel ?? 'EDUCATION',
            education,
            l10n,
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildInfoRow(
            'DOMICILE STATE',
            state,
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
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FamilyScholarshipsScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildMenuItem(
          icon: Icons.verified_user_outlined,
          title: l10n?.trustVerification ?? 'Trust & Verification',
          subtitle: l10n?.trustVerificationDesc ?? 'View verification status',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const VerificationStatusScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildMenuItem(
          icon: Icons.notifications_none_outlined,
          title: l10n?.notificationsSettings ?? 'Notifications',
          subtitle: l10n?.notificationsSettingsDesc ?? 'Scholarship alerts and updates',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildMenuItem(
          icon: Icons.settings_outlined,
          title: l10n?.settingsLabel ?? 'Settings',
          subtitle: l10n?.settingsDesc ?? 'App preferences',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
        ),
      ],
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
