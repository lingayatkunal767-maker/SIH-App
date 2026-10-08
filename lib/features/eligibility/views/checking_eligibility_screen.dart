import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/eligibility/views/scholarships_for_you_screen.dart';
import 'package:sih_app/features/eligibility/services/eligibility_ai_service.dart';

enum _StepStatus { complete, inProgress, waiting }

class CheckingEligibilityScreen extends StatefulWidget {
  const CheckingEligibilityScreen({super.key});

  @override
  State<CheckingEligibilityScreen> createState() => _CheckingEligibilityScreenState();
}

class _CheckingEligibilityScreenState extends State<CheckingEligibilityScreen> {
  int _currentStep = 0;
  Map<String, dynamic>? _aiResults;

  @override
  void initState() {
    super.initState();
    _startProcess();
  }

  Future<void> _startProcess() async {
    final aiFuture = EligibilityAIService().analyzeEligibility();
    
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _currentStep = 1);
    
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _currentStep = 2);
    
    _aiResults = await aiFuture;
    
    if (!mounted) return;
    setState(() => _currentStep = 3);
    
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ScholarshipsForYouScreen(aiResults: _aiResults),
      ),
    );
  }

  _StepStatus _getStatus(int stepIndex) {
    if (_currentStep > stepIndex) return _StepStatus.complete;
    if (_currentStep == stepIndex) return _StepStatus.inProgress;
    return _StepStatus.waiting;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDF9F7);
    final roseCopper = const Color(0xFF4B2127);
    final textColor = const Color(0xFF2C151B);
    final textMid = const Color(0xFF4B2127);

    return Scaffold(
      backgroundColor: themeBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Checking Eligibility',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFF4E3E5),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person_outline, color: roseCopper, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top Divider
              Container(
                width: double.infinity,
                height: 1,
                color: const Color(0xFFEAD9DB),
              ),
              const SizedBox(height: 24),

              // Icon & Title
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E3E5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.manage_search, size: 32, color: roseCopper),
              ),
              const SizedBox(height: 16),
              Text(
                'Checking your eligibility',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Text(
                  'We\'re checking your profile and DigiVault documents.',
                  style: TextStyle(
                    fontSize: 14,
                    color: textMid,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),

              // Stepper Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEAD9DB)),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: Column(
                    children: [
                      _buildStepItem(
                        context: context,
                        isLast: false,
                        status: _getStatus(0),
                        title: 'Checking profile information',
                        subtitle: 'Caste, residence & student records',
                        badgeText: _getStatus(0) == _StepStatus.complete ? 'COMPLETE' : 'In progress...',
                      ),
                      _buildStepItem(
                        context: context,
                        isLast: false,
                        status: _getStatus(1),
                        title: 'Verifying documents',
                        subtitle: 'Income certificate, DigiVault authentication',
                        badgeText: _getStatus(1) == _StepStatus.complete ? 'COMPLETE' : (_getStatus(1) == _StepStatus.inProgress ? 'In progress...' : 'WAITING'),
                      ),
                      _buildStepItem(
                        context: context,
                        isLast: false,
                        status: _getStatus(2),
                        title: 'AI Matching criteria',
                        subtitle: 'Scanning Central & State tribal welfare schemes',
                        badgeText: _getStatus(2) == _StepStatus.complete ? 'COMPLETE' : (_getStatus(2) == _StepStatus.inProgress ? 'In progress...' : 'WAITING'),
                      ),
                      _buildStepItem(
                        context: context,
                        isLast: true,
                        status: _getStatus(3),
                        title: 'Preparing AI results',
                        subtitle: 'Calculating eligible benefits and grants',
                        badgeText: _getStatus(3) == _StepStatus.complete ? 'COMPLETE' : (_getStatus(3) == _StepStatus.inProgress ? 'In progress...' : 'WAITING'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Info Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6EAEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEAD9DB)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: roseCopper,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Please wait a moment while we analyze the schemes.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: textColor,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const SizedBox(height: 24),

              // Footer Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF9F7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAD9DB)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_user_outlined, size: 12, color: roseCopper),
                    const SizedBox(width: 6),
                    Text(
                      'Ministry of Tribal Affairs • Government of India',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: textMid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n, roseCopper),
    );
  }

  Widget _buildStepItem({
    required BuildContext context,
    required bool isLast,
    required _StepStatus status,
    required String title,
    required String subtitle,
    required String badgeText,
  }) {
    final textColor = const Color(0xFF2C151B);
    final textMid = const Color(0xFF4B2127);
    
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              _buildStepIcon(status),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: const Color(0xFFEAD9DB),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: status == _StepStatus.waiting ? textMid : textColor,
                          ),
                        ),
                      ),
                      _buildBadge(status, badgeText),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: textMid,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIcon(_StepStatus status) {
    final greenColor = const Color(0xFF4C8561);
    final roseCopper = const Color(0xFF4B2127);
    final waitColor = const Color(0xFFC0A9AB);
    final waitBorder = const Color(0xFFEAD9DB);

    switch (status) {
      case _StepStatus.complete:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: greenColor),
            color: Colors.white,
          ),
          child: Icon(Icons.check, size: 14, color: greenColor),
        );
      case _StepStatus.inProgress:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: roseCopper,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        );
      case _StepStatus.waiting:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: waitBorder),
            color: Colors.white,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: waitColor,
            ),
          ),
        );
    }
  }

  Widget _buildBadge(_StepStatus status, String text) {
    Color bgColor;
    Color textColor;
    
    switch (status) {
      case _StepStatus.complete:
        bgColor = const Color(0xFFE8F2EC);
        textColor = const Color(0xFF4C8561);
        break;
      case _StepStatus.inProgress:
        bgColor = const Color(0xFFF4E3E5);
        textColor = const Color(0xFF4B2127);
        break;
      case _StepStatus.waiting:
        bgColor = const Color(0xFFF6EEED);
        textColor = const Color(0xFF8D8384);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildBottomNav(AppLocalizations? l10n, Color roseCopper) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEAD9DB))),
      ),
      child: BottomNavigationBar(
        currentIndex: 1, // Applications tab conceptually
        onTap: (index) {},
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: roseCopper,
        unselectedItemColor: const Color(0xFF4B2127),
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n?.navHome ?? 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.description_outlined),
            activeIcon: const Icon(Icons.description),
            label: l10n?.navApplications ?? 'Applications',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.folder_outlined),
            activeIcon: const Icon(Icons.folder),
            label: l10n?.navDigiVault ?? 'DigiVault',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.payments_outlined),
            activeIcon: const Icon(Icons.payments),
            label: l10n?.navPayments ?? 'Payments',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n?.navProfile ?? 'Profile',
          ),
        ],
      ),
    );
  }
}
