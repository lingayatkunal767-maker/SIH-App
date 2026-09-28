import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class VerificationStatusScreen extends StatelessWidget {
  const VerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDFBF7);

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
                      l10n?.officialStudentRecord ?? 'OFFICIAL STUDENT RECORD',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Color(0xFF5D3F2E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n?.verificationStatusTitle ?? 'Verification Status',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1E1E),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n?.verificationStatusDesc ?? 'Official verification status of your scholarship profile credentials.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF4A4A4A),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildVerificationList(l10n),
                    const SizedBox(height: 32),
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
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF5D3F2E)),
            onPressed: () => Navigator.pop(context),
          ),
          Column(
            children: [
              Text(
                l10n?.navProfile ?? 'Profile',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n?.ministryOfTribalAffairsSubtitle ?? 'MINISTRY OF TRIBAL AFFAIRS',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: Color(0xFF5D3F2E),
                ),
              ),
            ],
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
      ),
    );
  }

  Widget _buildVerificationList(AppLocalizations? l10n) {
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
          _buildListItem(l10n?.identityLabel ?? 'Identity', l10n),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildListItem(l10n?.stCertificateLabel ?? 'ST Certificate', l10n),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildListItem(l10n?.familyIncomeLabel ?? 'Family Income', l10n),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildListItem(l10n?.educationLabel ?? 'Education', l10n),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildListItem(l10n?.institutionLabel ?? 'Institution', l10n),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildListItem(l10n?.domicileLabel ?? 'Domicile', l10n),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F5)),
          _buildListItem(l10n?.bankDbtLabel ?? 'Bank / DBT', l10n, isLast: true),
        ],
      ),
    );
  }

  Widget _buildListItem(String title, AppLocalizations? l10n, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: isLast ? 24 : 20,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E1E1E),
              ),
            ),
          ),
          Row(
            children: [
              _buildVerifiedPill(l10n),
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9E9E9E)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedPill(AppLocalizations? l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 12, color: Color(0xFF2E7D32)),
          const SizedBox(width: 4),
          Text(
            l10n?.verifiedBadge ?? 'Verified',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(AppLocalizations? l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.verified_user, size: 16, color: Color(0xFF5D3F2E)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            l10n?.verifiedCredentialsAuthenticated ?? 'Verified credentials are authenticated through national and state registries via DigiLocker.',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF5D3F2E),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
