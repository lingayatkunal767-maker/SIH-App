import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sih_app/features/home/views/home_screen.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/core/services/realtime_service.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';

class OtpScreen extends StatefulWidget {
  final String mobileNumber;

  const OtpScreen({super.key, required this.mobileNumber});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
    GlobalJagoFab.hide();
    for (int i = 0; i < 6; i++) {
      _focusNodes[i].addListener(() {
        setState(() {});
      });
    }

    // Simulate auto-fill all 6 digits for seamless demo recording
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        const demoOtp = ['4', '8', '2', '9', '1', '6'];
        for (int i = 0; i < 6; i++) {
          _controllers[i].text = demoOtp[i];
        }
        FocusScope.of(context).unfocus();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  Widget _buildOtpBox(int index) {
    bool isFocused = _focusNodes[index].hasFocus;
    bool hasValue = _controllers[index].text.isNotEmpty;

    return Container(
      height: 56,
      width: 48,
      decoration: BoxDecoration(
        color: hasValue || isFocused ? const Color(0xFFFBE9EB) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFocused ? const Color(0xFF4B2127) : Colors.grey.shade200,
          width: isFocused ? 1.5 : 1,
        ),
      ),
      child: Center(
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [
            LengthLimitingTextInputFormatter(1),
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF36151C),
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            counterText: '',
          ),
          onChanged: (value) => _onOtpChanged(value, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Mask the mobile number for display
    String maskedNumber = "";
    if (widget.mobileNumber.length >= 10) {
      maskedNumber = "+91 ${widget.mobileNumber.substring(0, 5)} \u2022\u2022\u2022\u2022\u2022";
    } else {
      maskedNumber = "+91 \u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022\u2022";
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F6), // Light pink background
      body: SafeArea(
        child: Column(
          children: [
            // App Bar (Top)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, color: Color(0xFF36151C)),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Identity Verification',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF36151C),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4B2127),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.person_outline, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    // Illustration Mockup
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background soft circles
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFBE9EB).withOpacity(0.6),
                          ),
                        ),
                        // Dots around it
                        Positioned(top: 20, left: 10, child: Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFBE9EB)))),
                        Positioned(bottom: 20, right: 10, child: Container(width: 4, height: 4, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFBE9EB)))),
                        // Phone body
                        Container(
                          width: 70,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFFBE9EB), width: 3),
                          ),
                        ),
                        // Top line of phone
                        Positioned(
                          top: 20,
                          child: Container(width: 20, height: 3, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                        ),
                        // Password Pill
                        Positioned(
                          top: 40,
                          left: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.lock, size: 12, color: Color(0xFF4B2127)),
                                const SizedBox(width: 6),
                                Row(
                                  children: List.generate(
                                    4,
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 2),
                                      width: 4,
                                      height: 4,
                                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF4B2127)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Shield Check
                        Positioned(
                          bottom: 25,
                          right: 15,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(Icons.shield, size: 48, color: Color(0xFF4B2127)),
                              const Icon(Icons.check, size: 24, color: Colors.white),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Title
                    Text(
                      l10n?.verifyMobileNumber ?? 'Verify Your Number',
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF36151C),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Subtitle (We sent a code to...)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${l10n?.weSentCodeTo ?? 'We sent a 6-digit code to'} ',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          maskedNumber,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF36151C),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFBE9EB),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit, size: 12, color: Color(0xFF4B2127)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // OTP Input Fields
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) => _buildOtpBox(index)),
                    ),
                    const SizedBox(height: 24),

                    // Auto-detecting SMS Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE9EB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.circle, size: 6, color: Color(0xFF4B2127)),
                          const SizedBox(width: 6),
                          const Icon(Icons.graphic_eq, size: 14, color: Color(0xFF4B2127)),
                          const SizedBox(width: 6),
                          Text(
                            l10n?.autoDetectingSms ?? 'Auto-detecting SMS verification...',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF4B2127),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Verify & Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () async {
                          final student = await SupabaseService.loginWithMobile(widget.mobileNumber);
                          if (context.mounted) {
                            GlobalJagoFab.show();
                            // Start realtime subscriptions for this student
                            if (student != null) {
                              context.read<RealtimeService>().subscribe(student.id);
                            }
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const HomeScreen()),
                              (route) => false,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4B2127),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          l10n?.verifyAndContinue ?? 'Verify & Continue',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Resend in 00:00 Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE9EB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.hourglass_empty, size: 14, color: Color(0xFF4B2127)),
                          SizedBox(width: 8),
                          Text(
                            'Resend in ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF36151C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '00:00',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF4B2127),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Didn't receive code? Resend
                    RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        children: [
                          TextSpan(text: l10n?.didntReceiveOtp ?? "Didn't receive code? "),
                          const TextSpan(
                            text: "Resend code",
                            style: TextStyle(
                              color: Color(0xFF4B2127),
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Use a different mobile number
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone_android, size: 16, color: Color(0xFF4B2127)),
                          SizedBox(width: 8),
                          Text(
                            'Use a different mobile number',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4B2127),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Protected Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE9EB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_user_outlined, size: 14, color: Color(0xFF4B2127)),
                          SizedBox(width: 6),
                          Text(
                            'Protected by NSP Security · 256-bit SSL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B2127),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Decorative diamonds
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        10,
                        (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Icon(Icons.diamond, size: 10, color: Colors.grey.shade300),
                        ),
                      ),
                    ),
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
}
