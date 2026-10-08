import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/scholarship_details_screen.dart';

class NewApplicationScreen extends StatefulWidget {
  const NewApplicationScreen({super.key});

  @override
  State<NewApplicationScreen> createState() => _NewApplicationScreenState();
}

class _NewApplicationScreenState extends State<NewApplicationScreen> {
  int _selectedSchemeIndex = 0; // Default to Pre-Matric

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF4B2127);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.arrow_back, color: Color(0xFF36151C)),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        l10n?.newApplication ?? 'New Application',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF36151C),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBE9EB),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE5D5D8)),
                    ),
                    child: Icon(Icons.account_balance, color: primaryBrown, size: 20),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Header Section
                    Text(
                      l10n?.chooseScholarship ?? 'Choose Scholarship',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF36151C),
                        fontFamily: 'serif', 
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n?.selectScholarshipScheme ?? 'Select a scholarship scheme to continue',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF4B2127),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Scheme Cards
                    _buildSchemeCard(
                      index: 0,
                      icon: Icons.menu_book,
                      title: l10n?.preMatricScholarship ?? 'Pre-Matric Scholarship',
                      subtitle: l10n?.forClass9And10 ?? 'For Class 9 and 10 students',
                      isEligible: true,
                    ),
                    const SizedBox(height: 12),
                    
                    _buildSchemeCard(
                      index: 1,
                      icon: Icons.school,
                      title: l10n?.postMatricScholarship ?? 'Post-Matric Scholarship',
                      subtitle: l10n?.forClass11And12 ?? 'For Class 11, 12, Degree & Diploma',
                      isEligible: true,
                      isCompleted: true,
                    ),
                    const SizedBox(height: 12),
                    
                    _buildSchemeCard(
                      index: 2,
                      icon: Icons.military_tech,
                      title: l10n?.topClassScholarship ?? 'Top Class Scholarship',
                      subtitle: l10n?.forPremierInstitutes ?? 'For premier institutes (IITs, NITs, IIMs)',
                      isEligible: false,
                    ),
                    const SizedBox(height: 12),
                    
                    _buildSchemeCard(
                      index: 3,
                      icon: Icons.psychology,
                      title: l10n?.nfstScholarship ?? 'National Fellowship for ST Students (NFST)',
                      subtitle: l10n?.forMphilPhd ?? 'For M.Phil and Ph.D. scholars',
                      isEligible: false,
                    ),
                    const SizedBox(height: 12),
                    
                    _buildSchemeCard(
                      index: 4,
                      icon: Icons.public,
                      title: l10n?.nosScholarship ?? 'National Overseas Scholarship (NOS)',
                      subtitle: l10n?.forPostgradAbroad ?? 'For postgraduate studies abroad',
                      isEligible: false,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ScholarshipDetailsScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBrown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n?.continueButton ?? 'Continue',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    );
  }

  Widget _buildSchemeCard({
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isEligible,
    bool isCompleted = false,
  }) {
    final bool isSelected = _selectedSchemeIndex == index;
    final primaryBrown = const Color(0xFF4B2127);
    final l10n = AppLocalizations.of(context);

    return GestureDetector(
      onTap: isCompleted ? null : () {
        setState(() {
          _selectedSchemeIndex = index;
        });
      },
      child: Opacity(
        opacity: isCompleted ? 0.6 : 1.0,
        child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryBrown : const Color(0xFFF3E8DF),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? primaryBrown : const Color(0xFFFBE9EB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : primaryBrown,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF36151C),
                    ),
                  ),
                  if (isCompleted) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Completed',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ] else if (isEligible) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE9EB),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n?.potentiallyEligible ?? 'Potentially Eligible',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: primaryBrown,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4B2127),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Radio Button indicator
            isCompleted
                ? const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 24),
                  )
                : Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? primaryBrown : const Color(0xFFFBE9EB),
                    ),
                  ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildBottomNav(AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5D5D8))),
      ),
      child: BottomNavigationBar(
        currentIndex: 1, // Applications tab is index 1
        onTap: (index) {
          if (index != 1) {
            // Navigate back and select the new tab on HomeScreen, or push Replacement?
            // In a real app with nested routing this might be different.
            // For now, popping to ApplicationsScreen and navigating is tricky without state callback.
            // We'll just pop.
            Navigator.of(context).pop();
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4B2127),
        unselectedItemColor: const Color(0xFF4B2127),
        selectedFontSize: 10,
        unselectedFontSize: 10,
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n?.navHome ?? 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.description_outlined),
            activeIcon: const Icon(Icons.description),
            label: l10n?.navApplications ?? 'Applied',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.lock_outline),
            activeIcon: const Icon(Icons.lock),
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
