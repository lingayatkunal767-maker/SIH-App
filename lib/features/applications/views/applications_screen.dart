import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/new_application_screen.dart';
import 'package:sih_app/features/applications/views/check_scholarship_status_screen.dart';

class ApplicationsScreen extends StatelessWidget {
  final Function(int) onNavigate;

  const ApplicationsScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF5D2A33);
    
    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Custom App Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E8DF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.account_balance, color: primaryBrown, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF5D2A33),
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            l10n?.applicationsTitle ?? 'Applications',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF36151C),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.notifications_none, color: primaryBrown),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E8DF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.account_balance, color: primaryBrown, size: 20),
                      ),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 32),
              
              // Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.applicationsTitle ?? 'Applications',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF36151C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n?.trackManageScholarships ?? 'Track & manage your scholarships',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5D2A33),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE5D5D8)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.search, color: Color(0xFF5D2A33)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // New Application Button
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const NewApplicationScreen()),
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
                          const Icon(Icons.add, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            l10n?.newApplication ?? 'New Application',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n?.startApplyingForNew ?? 'Start applying for a new scholarship scheme',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5D2A33),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              // My Applications Section Header
              Row(
                children: [
                  Text(
                    l10n?.myApplications ?? 'My Applications',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF36151C),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8DF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      l10n?.activeCount ?? '2 Active',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: primaryBrown,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n?.updatedToday ?? 'Updated today',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF5D2A33),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Application Card 1 (Under Verification)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5D5D8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n?.postMatricScholar ?? 'Post-Matric Scholar',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF36151C),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n?.ay202425MotaScheme ?? 'AY 2024–25 • MoTA Scheme',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5D2A33),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFE8E2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            l10n?.underVerification ?? 'Under Verification',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primaryBrown,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    // Stepper
                    _buildStepper(l10n),
                    
                    const SizedBox(height: 24),
                    
                    // Details Box
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCF4F0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n?.applicationId ?? 'Application ID',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5D2A33),
                                ),
                              ),
                              const Text(
                                'MOTA-PMS-2024-8921',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF36151C),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n?.submittedOn ?? 'Submitted on',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5D2A33),
                                ),
                              ),
                              const Text(
                                '18 Oct 2024',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF36151C),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // View Button
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CheckScholarshipStatusScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryBrown,
                          side: BorderSide(color: primaryBrown, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n?.viewApplicationDetails ?? 'View Application Details',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Application Card 2 (Draft)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5D5D8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n?.topClassScholarship ?? 'Top Class Scholarship',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF36151C),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n?.ay202425HigherEd ?? 'AY 2024–25 • Higher Education',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5D2A33),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8DF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            l10n?.draft ?? 'Draft',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primaryBrown,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Draft Info Box
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCF4F0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.edit_note, color: primaryBrown, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n?.pausedAtStep3 ?? 'Paused at Step 3 of 4: Course Details',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF36151C),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n?.infoSavedSafely ?? 'Your entered information is saved safely.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF5D2A33),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Continue Button
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBrown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n?.continueApplication ?? 'Continue Application',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20), // Padding for bottom nav
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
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
        onTap: onNavigate,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF5D2A33),
        unselectedItemColor: const Color(0xFF5D2A33),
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

  Widget _buildStepper(AppLocalizations? l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStep(l10n?.stepSubmitted ?? 'Submitted', state: StepState.completed, isFirst: true),
        Expanded(child: _buildLine(true)),
        _buildStep(l10n?.stepVerification ?? 'Verification', state: StepState.current),
        Expanded(child: _buildLine(false)),
        _buildStep(l10n?.stepSanction ?? 'Sanction', state: StepState.pending),
        Expanded(child: _buildLine(false)),
        _buildStep(l10n?.stepPayment ?? 'Payment', state: StepState.pending, isLast: true),
      ],
    );
  }

  Widget _buildLine(bool isCompleted) {
    return Container(
      height: 2,
      margin: const EdgeInsets.only(top: 12),
      color: isCompleted ? const Color(0xFF5D2A33) : const Color(0xFFE5D5D8),
    );
  }

  Widget _buildStep(String label, {required StepState state, bool isFirst = false, bool isLast = false}) {
    final primaryBrown = const Color(0xFF5D2A33);
    
    Widget circle;
    if (state == StepState.completed) {
      circle = Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: Color(0xFF378759), // Green checkmark
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 16, color: Colors.white),
      );
    } else if (state == StepState.current) {
      circle = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: primaryBrown,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFF3E8DF), width: 4), // Outer light brown ring
        ),
      );
    } else {
      circle = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5D5D8), width: 2),
        ),
        child: Center(
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFFE5D5D8),
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        circle,
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: state != StepState.pending ? FontWeight.w700 : FontWeight.w500,
            color: state != StepState.pending ? primaryBrown : const Color(0xFF5D2A33),
          ),
        ),
      ],
    );
  }
}

enum StepState {
  completed,
  current,
  pending
}
