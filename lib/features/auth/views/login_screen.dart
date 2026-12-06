import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'otp_screen.dart';
import 'eligibility_screen.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _mobileController = TextEditingController();

  @override
  void initState() {
    super.initState();
    GlobalJagoFab.hide();
    _mobileController.text = '9876543210';
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F6),
      body: Column(
        children: [
          // Header Section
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
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Top Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.account_balance, color: Colors.white.withOpacity(0.9), size: 14),
                        const SizedBox(width: 8),
                        Text(
                          l10n?.dhritiMota ?? 'MOTA · DHRITI PORTAL',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // App Logo Box
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5F6),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          color: const Color(0xFF5E2B35),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Sub Header MOTA DHRITI PORTAL
                  Text(
                    l10n?.dhritiMota ?? 'MOTA · DHRITI PORTAL',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 4),
                  
                  // Welcome Back
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Access your scholarship services
                  Text(
                    l10n?.accessScholarshipServices ?? 'Access your scholarship services',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          
          // Bottom Section
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Form Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row: MOBILE NUMBER | OTP Login
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n?.mobileNumber ?? 'MOBILE NUMBER',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF36151C)),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF8C4A57)),
                                const SizedBox(width: 4),
                                Text(
                                  l10n?.otpLoginPill ?? 'OTP Login',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF8C4A57)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Input Field
                        Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF5F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              // Flag/Prefix (simulate with icon and text)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  children: [
                                    // Placeholder for flag, using a small box with IN
                                    Container(
                                      width: 22,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(2),
                                        border: Border.all(color: Colors.grey.shade400, width: 0.5),
                                      ),
                                      child: const Center(
                                        child: Text('IN', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black54)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text('+91', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF36151C))),
                                  ],
                                ),
                              ),
                              Container(width: 1, height: 24, color: Colors.grey.shade300),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _mobileController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF36151C)),
                                  decoration: InputDecoration(
                                    hintText: l10n?.enterTenDigitHint ?? 'Enter 10-digit number',
                                    hintStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: Color(0xFF9E9E9E)),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // We'll send an OTP
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2.0),
                              child: Icon(Icons.shield_outlined, size: 14, color: Color(0xFF757575)),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n?.sendOtpVerification ?? "We'll send an OTP for secure verification",
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF757575)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // Get OTP Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              final text = _mobileController.text.trim();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OtpScreen(
                                    mobileNumber: text.isEmpty ? '9876543210' : text,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4B2127),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(l10n?.getOtpButton ?? 'Get OTP', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Quick Persona Selection for Testing
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF5F6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5D5D8)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.switch_account_outlined, size: 14, color: Color(0xFF4B2127)),
                                  SizedBox(width: 6),
                                  Text(
                                    'SELECT DEMO STUDENT',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: Color(0xFF4B2127),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {
                                          _mobileController.text = '9876543210';
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                        decoration: BoxDecoration(
                                          color: _mobileController.text == '9876543210'
                                              ? const Color(0xFF4B2127)
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: _mobileController.text == '9876543210'
                                                ? const Color(0xFF4B2127)
                                                : Colors.grey.shade300,
                                            width: _mobileController.text == '9876543210' ? 1.5 : 1,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Rahul Gavit',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: _mobileController.text == '9876543210'
                                                          ? Colors.white
                                                          : const Color(0xFF36151C),
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: _mobileController.text == '9876543210'
                                                        ? Colors.white.withValues(alpha: 0.2)
                                                        : const Color(0xFFE8F5E9),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    'Existing',
                                                    style: TextStyle(
                                                      fontSize: 8,
                                                      fontWeight: FontWeight.bold,
                                                      color: _mobileController.text == '9876543210'
                                                          ? Colors.white
                                                          : const Color(0xFF2E7D32),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '98765-43210',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: _mobileController.text == '9876543210'
                                                    ? Colors.white.withValues(alpha: 0.85)
                                                    : const Color(0xFF757575),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {
                                          _mobileController.text = '9876543299';
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                        decoration: BoxDecoration(
                                          color: _mobileController.text == '9876543299'
                                              ? const Color(0xFF4B2127)
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: _mobileController.text == '9876543299'
                                                ? const Color(0xFF4B2127)
                                                : Colors.grey.shade300,
                                            width: _mobileController.text == '9876543299' ? 1.5 : 1,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Priya Murmu',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: _mobileController.text == '9876543299'
                                                          ? Colors.white
                                                          : const Color(0xFF36151C),
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: _mobileController.text == '9876543299'
                                                        ? Colors.white.withValues(alpha: 0.2)
                                                        : const Color(0xFFE3F2FD),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    'New',
                                                    style: TextStyle(
                                                      fontSize: 8,
                                                      fontWeight: FontWeight.bold,
                                                      color: _mobileController.text == '9876543299'
                                                          ? Colors.white
                                                          : const Color(0xFF1565C0),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '98765-43299',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: _mobileController.text == '9876543299'
                                                    ? Colors.white.withValues(alpha: 0.85)
                                                    : const Color(0xFF757575),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // OR divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text('OR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF9E9E9E))),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Create New Account
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EligibilityScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFBE9EB),
                        foregroundColor: const Color(0xFF4B2127),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.person_add_outlined, size: 18),
                          const SizedBox(width: 8),
                          Text(l10n?.createAccount ?? 'Create New Account', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Forgot Mobile Number
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.help_outline, size: 14, color: Color(0xFF4B2127)),
                      const SizedBox(width: 6),
                      Text(
                        l10n?.forgotMobileNumber ?? 'Forgot or changed your mobile number?',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF4B2127)),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Protected Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBE9EB),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_outline, size: 12, color: Color(0xFF4B2127)),
                        const SizedBox(width: 6),
                        Text(
                          l10n?.protectedNspDigiLocker ?? 'Protected by NSP & DigiLocker Security',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF4B2127)),
                        ),
                      ],
                    ),
                  ),
                  // Bottom padding
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
