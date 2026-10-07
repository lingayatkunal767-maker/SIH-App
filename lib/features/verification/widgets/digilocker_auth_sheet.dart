// lib/features/verification/widgets/digilocker_auth_sheet.dart

import 'package:flutter/material.dart';
import '../models/digilocker_models.dart';
import '../services/digilocker_service.dart';

enum DigiLockerStep {
  signIn,
  otpVerification,
  consentScope,
  verifying,
  success,
}

class DigiLockerAuthSheet extends StatefulWidget {
  final String? specificCategory;
  final void Function(Map<String, DigiLockerCertificate> verifiedDocuments) onVerificationComplete;

  const DigiLockerAuthSheet({
    super.key,
    this.specificCategory,
    required this.onVerificationComplete,
  });

  static Future<void> show(
    BuildContext context, {
    String? specificCategory,
    required void Function(Map<String, DigiLockerCertificate> verifiedDocuments) onVerificationComplete,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DigiLockerAuthSheet(
        specificCategory: specificCategory,
        onVerificationComplete: onVerificationComplete,
      ),
    );
  }

  @override
  State<DigiLockerAuthSheet> createState() => _DigiLockerAuthSheetState();
}

class _DigiLockerAuthSheetState extends State<DigiLockerAuthSheet> {
  final DigiLockerService _service = DigiLockerService();

  DigiLockerStep _currentStep = DigiLockerStep.signIn;
  int _selectedPersonaIndex = 0;
  bool _isCustomMode = false;
  bool _hidePin = true;
  bool _hasConsented = true;
  int _activeAuthTab = 0; // 0 = Aadhaar/Mobile, 1 = Username

  final TextEditingController _identifierController = TextEditingController(text: '98231 40582');
  final TextEditingController _pinController = TextEditingController(text: '140805');
  final List<TextEditingController> _otpControllers = [
    TextEditingController(text: '4'),
    TextEditingController(text: '8'),
    TextEditingController(text: '2'),
    TextEditingController(text: '9'),
    TextEditingController(text: '1'),
    TextEditingController(text: '6'),
  ];

  // Verification state
  String _currentStepText = '';
  double _currentProgress = 0.0;
  Map<String, DigiLockerCertificate>? _verifiedResult;
  Map<String, DigiLockerValidationResult> _existingVaultDocs = {};
  bool _checkedExisting = false;

  // Official DigiLocker Branding Colors
  static const Color digiNavy = Color(0xFF003366);
  static const Color digiRoyal = Color(0xFF0B4D9C);
  static const Color digiLightBlue = Color(0xFFEFF6FF);
  static const Color verifiedGreen = Color(0xFF16A34A);
  static const Color borderGrey = Color(0xFFCBD5E1);

  @override
  void initState() {
    super.initState();
    _applyPersona(0);
    _checkExistingVaultDocuments();
  }

  Future<void> _checkExistingVaultDocuments() async {
    final results = await _service.validateAllVaultDocuments();
    if (widget.specificCategory != null) {
      final specificResult = await _service.validateDocumentStatus(widget.specificCategory!);
      results[widget.specificCategory!] = specificResult;
    }
    if (mounted) {
      setState(() {
        _existingVaultDocs = results;
        _checkedExisting = true;
      });
    }
  }

  void _applyPersona(int index) {
    final p = DigiLockerStudentPersona.samplePersonas[index];
    setState(() {
      _selectedPersonaIndex = index;
      _isCustomMode = false;
      _identifierController.text = p.mobile;
      _pinController.text = '140805';
    });
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _pinController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _startVerification() async {
    if (!_hasConsented) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the DigiLocker consent checkbox to proceed.'),
          backgroundColor: Color(0xFFB91C1C),
        ),
      );
      return;
    }

    setState(() {
      _currentStep = DigiLockerStep.verifying;
      _currentStepText = 'Connecting to DigiLocker National Gateway...';
      _currentProgress = 0.20;
    });

    try {
      final persona = _isCustomMode
          ? DigiLockerStudentPersona(
              id: 'CITIZEN_USER',
              name: 'Registered ST Scholar',
              dob: '14/08/2005',
              gender: 'Male',
              mobile: _identifierController.text.trim(),
              maskedAadhaar: 'XXXX-XXXX-${_identifierController.text.trim().replaceAll(' ', '').substring((_identifierController.text.trim().replaceAll(' ', '').length - 4).clamp(0, _identifierController.text.trim().length))}',
              tribeCategory: 'Scheduled Tribe (Gond)',
              casteCertificateNo: 'ST/MH/2023/88491',
              incomeCertificateNo: 'INC/MH/2024/11942',
              annualIncome: '₹ 1,20,000 / year',
              state: 'Maharashtra',
              district: 'Nandurbar',
              issuingAuthority: 'Sub-Divisional Officer & Executive Magistrate, Nandurbar',
              photoUrl: '',
            )
          : DigiLockerStudentPersona.samplePersonas[_selectedPersonaIndex];

      Map<String, DigiLockerCertificate> results = {};

      if (widget.specificCategory != null) {
        setState(() {
          _currentStepText = 'Retrieving ${widget.specificCategory} from State Repository...';
          _currentProgress = 0.55;
        });
        await Future.delayed(const Duration(milliseconds: 600));

        final cert = await _service.fetchSingleDocument(
          docCategory: widget.specificCategory!,
          persona: persona,
        );

        setState(() {
          _currentStepText = 'Validating MeitY PKI Digital Signature...';
          _currentProgress = 0.90;
        });
        await Future.delayed(const Duration(milliseconds: 500));

        results[widget.specificCategory!] = cert;
      } else {
        // Multi-document verification (Registration flow)
        results = await _service.verifyAndFetchRegistrationDocuments(
          persona: persona,
          onStepUpdate: (step, progress) {
            if (mounted) {
              setState(() {
                _currentStepText = step;
                _currentProgress = progress;
              });
            }
          },
        );
      }

      if (mounted) {
        setState(() {
          _currentStep = DigiLockerStep.success;
          _verifiedResult = results;
        });

        widget.onVerificationComplete(results);

        await Future.delayed(const Duration(milliseconds: 1400));
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentStep = DigiLockerStep.consentScope;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('DigiLocker service error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAccountSwitcher() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.account_circle, color: digiRoyal, size: 24),
            SizedBox(width: 8),
            Text(
              'Select Citizen Account',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: digiNavy),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...List.generate(DigiLockerStudentPersona.samplePersonas.length, (i) {
              final p = DigiLockerStudentPersona.samplePersonas[i];
              final isSelected = !_isCustomMode && _selectedPersonaIndex == i;
              return ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                selected: isSelected,
                selectedTileColor: digiLightBlue,
                leading: CircleAvatar(
                  backgroundColor: isSelected ? digiRoyal : const Color(0xFFE2E8F0),
                  child: Text(
                    p.name[0],
                    style: TextStyle(color: isSelected ? Colors.white : digiNavy, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('${p.tribeCategory} • ${p.district}, ${p.state}', style: const TextStyle(fontSize: 11)),
                trailing: isSelected ? const Icon(Icons.check_circle, color: verifiedGreen, size: 20) : null,
                onTap: () {
                  Navigator.pop(ctx);
                  _applyPersona(i);
                },
              );
            }),
            const Divider(),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFF1F5F9),
                child: Icon(Icons.edit, size: 18, color: digiRoyal),
              ),
              title: const Text('Enter Other Credentials', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: const Text('Sign in with any other registered Aadhaar / Mobile', style: TextStyle(fontSize: 11)),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _isCustomMode = true;
                  _identifierController.clear();
                  _pinController.clear();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // National Tricolor Ribbon Stripe (Authentic Government of India Branding)
            SizedBox(
              height: 4,
              child: Row(
                children: const [
                  Expanded(child: ColoredBox(color: Color(0xFFFF9933))), // Saffron
                  Expanded(child: ColoredBox(color: Colors.white)),
                  Expanded(child: ColoredBox(color: Color(0xFF138808))), // India Green
                ],
              ),
            ),

            Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 10,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Official DigiLocker & MeriPehchaan Header
                  _buildHeaderBar(),

                  const SizedBox(height: 14),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 14),

                  // Step Content
                  _buildStepContent(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBar() {
    return Row(
      children: [
        // Official DigiLocker Cloud Logo
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: digiRoyal,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.cloud_done, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Row(
                children: [
                  Text(
                    'DigiLocker',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: digiNavy,
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    '• MeriPehchaan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              Text(
                'National e-Governance Division • Govt. of India',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFF64748B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Security Badge (Compact, non-overflowing)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock, size: 11, color: digiRoyal),
              SizedBox(width: 4),
              Text(
                'SSL Secure',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: digiNavy),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case DigiLockerStep.signIn:
        return _buildSignInStep();
      case DigiLockerStep.otpVerification:
        return _buildOtpStep();
      case DigiLockerStep.consentScope:
        return _buildConsentScopeStep();
      case DigiLockerStep.verifying:
        return _buildLoadingStep();
      case DigiLockerStep.success:
        return _buildSuccessStep();
    }
  }

  // STEP 1: AUTHENTIC DIGILOCKER SIGN-IN
  Widget _buildSignInStep() {
    final activePersona = DigiLockerStudentPersona.samplePersonas[_selectedPersonaIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Service requesting banner
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.shield_outlined, color: digiRoyal, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'DHRITI Portal (Ministry of Tribal Affairs) requests authentication to verify your scholarship eligibility.',
                style: TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.3),
              ),
            ),
          ],
        ),

        if (_checkedExisting)
          _buildExistingStatusBanner(),

        const SizedBox(height: 14),

        // Tabs: "Aadhaar / Mobile" vs "Username"
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _activeAuthTab = 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _activeAuthTab == 0 ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: _activeAuthTab == 0
                          ? const [BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2))]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Aadhaar / Mobile',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _activeAuthTab == 0 ? digiNavy : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _activeAuthTab = 1),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _activeAuthTab == 1 ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: _activeAuthTab == 1
                          ? const [BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2))]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'DigiLocker Username',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _activeAuthTab == 1 ? digiNavy : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Input 1: Aadhaar or Mobile
        TextField(
          controller: _identifierController,
          keyboardType: TextInputType.phone,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            labelText: _activeAuthTab == 0 ? '10-digit Mobile / 12-digit Aadhaar' : 'DigiLocker Username',
            labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            prefixIcon: Icon(
              _activeAuthTab == 0 ? Icons.phone_android_outlined : Icons.person_outline,
              size: 20,
              color: digiRoyal,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderGrey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: digiRoyal, width: 1.5),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Input 2: 6-digit Security PIN
        TextField(
          controller: _pinController,
          obscureText: _hidePin,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2, color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            labelText: '6-digit DigiLocker Security PIN',
            labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B), letterSpacing: 0),
            counterText: '',
            prefixIcon: const Icon(Icons.pin_outlined, size: 20, color: digiRoyal),
            suffixIcon: IconButton(
              icon: Icon(_hidePin ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: const Color(0xFF64748B)),
              onPressed: () => setState(() => _hidePin = !_hidePin),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderGrey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: borderGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: digiRoyal, width: 1.5),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Forgot Security PIN
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'Forgot Security PIN?',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: digiRoyal),
          ),
        ),

        const SizedBox(height: 12),

        // Native SmartLock / Autofill Assistant (Realistic Android Style)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.key, size: 14, color: digiRoyal),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  !_isCustomMode
                      ? 'Autofill: ${activePersona.name} (${activePersona.tribeCategory.replaceAll('Scheduled Tribe', 'ST')})'
                      : 'Custom Credentials',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _showAccountSwitcher,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swap_horiz, size: 12, color: digiRoyal),
                      SizedBox(width: 3),
                      Text(
                        'Switch',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: digiRoyal),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Primary "Sign In" Button
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton.icon(
            onPressed: () {
              if (_identifierController.text.trim().isEmpty || _pinController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter your mobile/Aadhaar and 6-digit PIN.')),
                );
                return;
              }
              setState(() {
                _currentStep = DigiLockerStep.otpVerification;
              });
            },
            icon: const Icon(Icons.login, size: 18),
            label: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            style: ElevatedButton.styleFrom(
              backgroundColor: digiNavy,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Footer Legal text
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.verified_user_outlined, size: 12, color: Color(0xFF64748B)),
              SizedBox(width: 4),
              Text(
                'Protected by Information Technology Act 2000 • MeitY',
                style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExistingStatusBanner() {
    if (!_checkedExisting) return const SizedBox.shrink();

    if (widget.specificCategory != null) {
      final res = _existingVaultDocs[widget.specificCategory!];
      if (res != null && res.isAlreadyFetched) {
        return Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.info_outline, size: 16, color: digiRoyal),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${widget.specificCategory} is already fetched & verified in DigiVault (${res.certificateNumber}). Re-authenticating will pull the latest digitally signed copy.',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF1E40AF), height: 1.3),
                ),
              ),
            ],
          ),
        );
      }
    } else {
      final fetchedList = _existingVaultDocs.values.where((r) => r.isAlreadyFetched).toList();
      if (fetchedList.isNotEmpty) {
        return Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.check_circle_outline, size: 16, color: verifiedGreen),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${fetchedList.length} scholarship document(s) already verified in your DigiVault. Proceeding will refresh gateway verification timestamps.',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF166534), height: 1.3),
                ),
              ),
            ],
          ),
        );
      }
    }
    return const SizedBox.shrink();
  }

  // STEP 2: REALISTIC 2FA OTP VERIFICATION
  Widget _buildOtpStep() {
    final activePersona = DigiLockerStudentPersona.samplePersonas[_selectedPersonaIndex];
    final last4 = activePersona.mobile.length >= 4
        ? activePersona.mobile.substring(activePersona.mobile.length - 4)
        : '4589';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: digiLightBlue,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: const Center(
            child: Icon(Icons.sms_outlined, color: digiRoyal, size: 24),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Two-Factor Authentication',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: digiNavy),
        ),
        const SizedBox(height: 4),
        Text(
          'DigiLocker has sent an OTP to your Aadhaar-linked mobile ending with •••• $last4',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), height: 1.3),
        ),
        const SizedBox(height: 16),

        // 6 OTP boxes
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, (i) {
            return Container(
              width: 38,
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: digiRoyal, width: 1.2),
              ),
              child: Center(
                child: Text(
                  _otpControllers[i].text,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: digiNavy),
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 12),

        // Auto-fetch chip & Resend timer
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt, size: 12, color: verifiedGreen),
                    SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'SMS Auto-detected: 482916',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: verifiedGreen),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Resend in 00:26',
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Submit OTP Button
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _currentStep = DigiLockerStep.consentScope;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: digiRoyal,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Verify OTP & Proceed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
          ),
        ),

        const SizedBox(height: 8),

        TextButton(
          onPressed: () {
            setState(() {
              _currentStep = DigiLockerStep.signIn;
            });
          },
          child: const Text('Change Mobile / Aadhaar', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        ),
      ],
    );
  }

  // STEP 3: OFFICIAL OAUTH 2.0 CONSENT & SCOPE SCREEN
  Widget _buildConsentScopeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // App Permission Connection Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.account_balance, size: 15, color: Color(0xFF4B2127)),
                    SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'DHRITI Portal',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.swap_horiz, size: 18, color: Color(0xFF94A3B8)),
              ),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_done, size: 15, color: digiRoyal),
                    SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'DigiLocker Repository',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: digiNavy),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Consent to Share Issued Documents',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: digiNavy),
        ),
        const SizedBox(height: 4),
        const Text(
          'DHRITI is requesting your permission to securely access the following issued certificates from your DigiLocker repository:',
          style: TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.3),
        ),

        const SizedBox(height: 10),

        // Requested Documents Summary (Scope)
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildScopeItem(
                widget.specificCategory ?? 'Aadhaar Card (UIDAI e-KYC Identity)',
                'Unique Identification Authority of India',
                isAlreadyFetched: widget.specificCategory != null
                    ? (_existingVaultDocs[widget.specificCategory!]?.isAlreadyFetched ?? false)
                    : (_existingVaultDocs['Aadhaar Identity']?.isAlreadyFetched ?? false),
                certNumber: widget.specificCategory != null
                    ? _existingVaultDocs[widget.specificCategory!]?.certificateNumber
                    : _existingVaultDocs['Aadhaar Identity']?.certificateNumber,
              ),
              if (widget.specificCategory == null) ...[
                _buildScopeItem(
                  'Scheduled Tribe (ST) Caste Certificate',
                  'State Tribal Welfare Authority',
                  isAlreadyFetched: _existingVaultDocs['ST Caste Certificate']?.isAlreadyFetched ?? false,
                  certNumber: _existingVaultDocs['ST Caste Certificate']?.certificateNumber,
                ),
                _buildScopeItem(
                  'Annual Income Certificate (FY 2024-25)',
                  'Revenue & Land Records Dept',
                  isAlreadyFetched: _existingVaultDocs['Income Certificate']?.isAlreadyFetched ?? false,
                  certNumber: _existingVaultDocs['Income Certificate']?.certificateNumber,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Purpose & Validity tags
        Row(
          children: const [
            Expanded(
              child: Text(
                'Purpose: ST Scholarship Verification',
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
              ),
            ),
            Text(
              'Validity: 15 Minutes',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: digiRoyal),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Consent Checkbox
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: _hasConsented,
                activeColor: digiRoyal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                onChanged: (val) => setState(() => _hasConsented = val ?? true),
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'I provide my consent to DigiLocker to share my verified certificates with Ministry of Tribal Affairs under Section 67C of IT Act 2000.',
                style: TextStyle(fontSize: 10.5, color: Color(0xFF475569), height: 1.3),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Action Buttons: Allow & Deny
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: Color(0xFF94A3B8)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Deny',
                  style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: _startVerification,
                icon: const Icon(Icons.verified_user, size: 16),
                label: Text(
                  widget.specificCategory != null ? 'Allow & Fetch' : 'Allow & Consent',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: digiRoyal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScopeItem(
    String title,
    String issuer, {
    bool isAlreadyFetched = false,
    String? certNumber,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isAlreadyFetched ? Icons.check_circle : Icons.verified_user_outlined,
            size: 15,
            color: isAlreadyFetched ? verifiedGreen : digiRoyal,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          if (isAlreadyFetched)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check, size: 10, color: Color(0xFF15803D)),
                  const SizedBox(width: 3),
                  Text(
                    certNumber != null && certNumber.isNotEmpty ? 'In Vault ($certNumber)' : 'In DigiVault',
                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                  ),
                ],
              ),
            )
          else
            Flexible(
              child: Text(
                issuer,
                style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
        ],
      ),
    );
  }

  // STEP 4: REALISTIC GATEWAY VERIFICATION PROGRESS
  Widget _buildLoadingStep() {
    return Column(
      children: [
        const SizedBox(height: 16),
        const SizedBox(
          width: 44,
          height: 44,
          child: CircularProgressIndicator(
            color: digiRoyal,
            strokeWidth: 3.5,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _currentStepText,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: digiNavy),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _currentProgress,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: const AlwaysStoppedAnimation<Color>(digiRoyal),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock, size: 12, color: Color(0xFF64748B)),
            SizedBox(width: 4),
            Text(
              'Government of India PKI Document Gateway (256-Bit SSL)',
              style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // STEP 5: SUCCESSFUL VERIFICATION & CERTIFICATE SYNC
  Widget _buildSuccessStep() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: Color(0xFFDCFCE7),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle, color: verifiedGreen, size: 34),
        ),
        const SizedBox(height: 12),
        const Text(
          'DigiLocker Verification Complete',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
        ),
        const SizedBox(height: 4),
        Text(
          '${_verifiedResult?.length ?? 0} official certificates linked to DigiVault',
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: _verifiedResult?.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.check, size: 14, color: verifiedGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.value.title,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      entry.value.certificateNumber,
                      style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B), fontFamily: 'monospace'),
                    ),
                  ],
                ),
              );
            }).toList() ?? [],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
