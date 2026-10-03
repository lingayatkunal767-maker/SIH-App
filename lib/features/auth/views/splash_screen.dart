import 'package:flutter/material.dart';
import 'language_selection_screen.dart';

import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    GlobalJagoFab.isVisible.value = false;
  }

  @override
  void dispose() {
    GlobalJagoFab.isVisible.value = true;
    super.dispose();
  }

  void _onContinue() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LanguageSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Circular background decorations
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer faint circle
                            Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.03),
                                  width: 1,
                                ),
                              ),
                            ),
                            // Inner faint circle
                            Container(
                              width: 170,
                              height: 170,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.06),
                                  width: 1,
                                ),
                              ),
                            ),
                            // Logo Container
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF5F6),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                // Real App Logo
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.asset(
                                    'assets/images/app_logo.png',
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                    color: const Color(0xFF5E2B35), // Tinting the logo with a darker color from palette
                                    // Removed error builder so no fallback icon is generated
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        // "DHRITI" Text
                        const Text(
                          'DHRITI',
                          style: TextStyle(
                            fontFamily: 'serif', 
                            fontSize: 48,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 2.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // "UNIFIED SCHOLARSHIP" with lines
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 30,
                              height: 1,
                              color: Colors.white.withOpacity(0.5),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'UNIFIED SCHOLARSHIP',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2.0,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 30,
                              height: 1,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // Tagline
                        Text(
                          'Education • Empowerment • Growth',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        
                        // Kept the Continue button you requested earlier
                        const SizedBox(height: 48),
                        
                        // Continue Button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40.0),
                          child: SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _onContinue,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF4F2618),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Continue',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Bottom Section
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0, top: 16.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.account_balance,
                      color: Colors.white.withOpacity(0.7),
                      size: 24,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ministry of Tribal Affairs',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'GOVERNMENT OF INDIA',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.0,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
