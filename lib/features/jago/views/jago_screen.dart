import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/application_details_screen.dart';

class JagoScreen extends StatefulWidget {
  const JagoScreen({super.key});

  @override
  State<JagoScreen> createState() => _JagoScreenState();
}

class _JagoScreenState extends State<JagoScreen> {
  static const Color _primaryRed = Color(0xFF7A3E48);
  static const Color _bgColor = Color(0xFFFFF5F6);
  static const Color _cardBg = Colors.white;
  static const Color _softPink = Color(0xFFFBE9EB);
  static const Color _borderColor = Color(0xFFE5D5D8);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF7A5C61);
  static const Color _textLight = Color(0xFF9E9E9E);
  static const Color _accentOrange = Color(0xFFE65100);

  final TextEditingController _msgController = TextEditingController();
  
  // To keep track of language state if needed
  String _currentLang = 'EN';

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              children: [
                _buildWelcomeHeader(l10n),
                const SizedBox(height: 16),
                _buildActionChips(l10n),
                const SizedBox(height: 24),
                _buildUserMessage(l10n),
                const SizedBox(height: 24),
                _buildBotResponse(l10n),
              ],
            ),
          ),
          _buildBottomInputArea(l10n),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _bgColor,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: _textDark),
        onPressed: () => Navigator.of(context).pop(),
      ),
      centerTitle: true,
      title: Column(
        children: [
          const Text(
            'JAGO',
            style: TextStyle(
              color: _primaryRed,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          Text(
            'MINISTRY OF TRIBAL AFFAIRS',
            style: TextStyle(
              color: _textMid,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: _primaryRed,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  'RG',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader(AppLocalizations? l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _primaryRed,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Icon(Icons.smart_toy, color: Colors.white, size: 28),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      text: "Hi, I'm JAGO. ",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: _textDark,
                        fontFamily: 'serif',
                      ),
                      children: [
                        TextSpan(
                          text: '•',
                          style: TextStyle(color: Color(0x7F7A3E48)), // transparent red
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _softPink,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.translate, size: 14, color: _primaryRed),
                        const SizedBox(width: 4),
                        Text(
                          _currentLang,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _primaryRed,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, size: 14, color: _primaryRed),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'How can I help you?',
                style: TextStyle(
                  fontSize: 15,
                  color: _textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionChips(AppLocalizations? l10n) {
    final actions = [
      {'icon': Icons.verified_user_outlined, 'label': l10n?.checkEligibility ?? 'Check Scholarship Eligibility'},
      {'icon': Icons.assignment_outlined, 'label': l10n?.checkScholarshipStatus ?? 'Check Application Status'},
      {'icon': Icons.folder_open_outlined, 'label': 'Documents Required'},
      {'icon': Icons.payments_outlined, 'label': 'Payment / DBT Status'},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: actions.map((a) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(a['icon'] as IconData, size: 14, color: _primaryRed),
              const SizedBox(width: 6),
              Text(
                a['label'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUserMessage(AppLocalizations? l10n) {
    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: _primaryRed,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
                topRight: Radius.circular(4),
              ),
            ),
            child: const Text(
              'What is the status of my Post-\nMatric Scholarship application?',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '10:24 AM',
                style: TextStyle(fontSize: 10, color: _textMid, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 4),
              Icon(Icons.done_all, size: 12, color: _primaryRed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBotResponse(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: _primaryRed,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.smart_toy, color: Colors.white, size: 14),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'JAGO • MoTA Assistant',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _textMid),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x05000000), // very light shadow
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 14, color: _textDark, height: 1.5),
                  children: [
                    const TextSpan(text: 'Your '),
                    TextSpan(
                      text: l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: ' (AY\n2024–25) is currently\n'),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Container(
                        margin: const EdgeInsets.only(right: 6, bottom: 2, top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE9EC), // slightly lighter rose
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n?.underVerification ?? 'UNDER VERIFICATION',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _primaryRed,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const TextSpan(text: 'by the District\nTribal Welfare Officer.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Internal Card for status
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _softPink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildStatusRow(
                      icon: Icons.badge_outlined,
                      title: l10n?.stCertificate ?? 'ST\nCertificate',
                      statusWidget: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_outline, size: 12, color: _textDark),
                            SizedBox(width: 4),
                            Text(
                              'Verified via\nDigiVault',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _textDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(height: 1, color: _borderColor),
                    ),
                    _buildStatusRow(
                      icon: Icons.warning_amber_rounded,
                      iconColor: _accentOrange,
                      title: l10n?.incomeCertificate ?? 'Income Certificate',
                      subtitle: 'Action needed — Update for FY 24-25',
                      subtitleColor: _accentOrange,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(height: 1, color: _borderColor),
                    ),
                    _buildStatusRow(
                      icon: Icons.account_balance_outlined,
                      title: 'DBT Status',
                      statusWidget: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline, size: 12, color: _textDark),
                            const SizedBox(width: 4),
                            Text(
                              l10n?.aadhaarSeeded ?? 'Aadhaar Seeded',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _textDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              
              // Review Button
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ApplicationDetailsScreen()));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0x197A3E48), // _primaryRed with opacity 0.1
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.upload_file_outlined, size: 16, color: _primaryRed),
                      SizedBox(width: 8),
                      Text(
                        'Review Income Certificate',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _primaryRed),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 16, color: _primaryRed),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          children: [
            Text(
              '10:25 AM',
              style: TextStyle(fontSize: 10, color: _textMid, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 12),
            Icon(Icons.volume_up_outlined, size: 12, color: _primaryRed),
            SizedBox(width: 4),
            Text(
              'Listen',
              style: TextStyle(fontSize: 10, color: _primaryRed, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusRow({
    required IconData icon,
    Color? iconColor,
    required String title,
    String? subtitle,
    Color? subtitleColor,
    Widget? statusWidget,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: iconColor ?? _textDark),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _textDark),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: subtitleColor ?? _textLight),
                ),
              ]
            ],
          ),
        ),
        if (statusWidget != null) statusWidget,
      ],
    );
  }

  Widget _buildBottomInputArea(AppLocalizations? l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: _cardBg,
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.verified_outlined, size: 12, color: _textDark),
                  SizedBox(width: 4),
                  Text(
                    'Official MoTA Guidance Desk',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _textDark),
                  ),
                ],
              ),
              Text(
                'Lang: EN / हिंदी / मराठी',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _textDark),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: _bgColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      const Icon(Icons.mic_none, color: _primaryRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          decoration: const InputDecoration(
                            hintText: 'Ask JAGO...',
                            hintStyle: TextStyle(color: _textMid, fontSize: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _primaryRed,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  onPressed: () {
                    // Send message action
                    _msgController.clear();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
