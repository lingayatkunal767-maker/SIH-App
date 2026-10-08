import 'package:flutter/material.dart';

class EligibilityRadarScreen extends StatelessWidget {
  const EligibilityRadarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check Eligibility', style: TextStyle(color: Color(0xFF36151C), fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF36151C)),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFFFF5F6),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.radar, size: 80, color: Color(0xFF4B2127)),
            const SizedBox(height: 24),
            const Text(
              'Eligibility Radar',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF36151C),
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Scanning for matching schemes based on your profile...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF4B2127),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: Color(0xFF4B2127)),
          ],
        ),
      ),
    );
  }
}
