import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/application_documents_screen.dart';

class ScholarInformationScreen extends StatefulWidget {
  const ScholarInformationScreen({super.key});

  @override
  State<ScholarInformationScreen> createState() => _ScholarInformationScreenState();
}

class _ScholarInformationScreenState extends State<ScholarInformationScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for Required Information
  final TextEditingController _mobileController = TextEditingController(text: '+91 98765 43210');
  final TextEditingController _emailController = TextEditingController(text: 'rahul.gavit@email.com');
  final TextEditingController _addressController = TextEditingController(text: 'Village Post Khadki, Taluka\nNavapur, Dist. Nandurbar - 425418');
  
  // Dropdown value
  String _selectedCourse = 'B.Tech Computer Engineering - 1st';
  final List<String> _courses = [
    'B.Tech Computer Engineering - 1st',
    'B.Tech Computer Engineering - 2nd',
    'B.Tech Computer Engineering - 3rd',
    'B.Tech Computer Engineering - 4th',
  ];

  // Controllers for Bank & DBT Details
  final TextEditingController _bankAccountController = TextEditingController(text: '306910402912');
  final TextEditingController _confirmBankAccountController = TextEditingController(text: '306910402912');
  final TextEditingController _ifscController = TextEditingController(text: 'BARB0NANDUR');
  final TextEditingController _bankNameController = TextEditingController(text: 'Bank of Baroda');
  final TextEditingController _accountHolderController = TextEditingController(text: 'Rahul Gavit');

  @override
  void dispose() {
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _bankAccountController.dispose();
    _confirmBankAccountController.dispose();
    _ifscController.dispose();
    _bankNameController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ApplicationDocumentsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF7A3E48);
    final readOnlyBgColor = const Color(0xFFFBE9EB);

    return Scaffold(
      backgroundColor: themeBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, l10n, primaryBrown),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStepOverline(l10n, primaryBrown),
                      const SizedBox(height: 8),
                      Text(
                        l10n?.yourInformationTitle ?? 'Your Information',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'serif',
                          color: Color(0xFF36151C),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n?.completeYourInfoToContinue ?? 'Complete your information to continue',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF7A5C61),
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Section 1: Scholar Profile Details (Read-only)
                      _buildSectionTitle(l10n?.scholarProfileDetails ?? 'Scholar Profile Details', primaryBrown),
                      const SizedBox(height: 4),
                      _buildSectionSubtitle(l10n?.preFilledOfficialScholarInfo ?? 'Pre-filled official scholar information from Digital Passport & DigiVault'),
                      const SizedBox(height: 20),
                      
                      _buildReadOnlyField(
                        label: l10n?.scholarNameLabel ?? 'Scholar Name',
                        value: 'Rahul Gavit',
                        icon: Icons.person_outline,
                        bgColor: readOnlyBgColor,
                      ),
                      _buildReadOnlyField(
                        label: l10n?.dobLabel ?? 'Date of Birth',
                        value: '14 August 2005',
                        icon: Icons.calendar_today_outlined,
                        bgColor: readOnlyBgColor,
                      ),
                      _buildReadOnlyField(
                        label: l10n?.genderLabel ?? 'Gender',
                        value: 'Male',
                        icon: Icons.wc_outlined,
                        bgColor: readOnlyBgColor,
                      ),
                      _buildReadOnlyField(
                        label: l10n?.stTribeCommunityLabel ?? 'ST Tribe Community',
                        value: 'Bhil Tribe (Scheduled Tribe)',
                        icon: Icons.groups_outlined,
                        bgColor: readOnlyBgColor,
                      ),
                      _buildReadOnlyField(
                        label: l10n?.stateDomicileLabel ?? 'State Domicile',
                        value: 'Maharashtra',
                        icon: Icons.location_on_outlined,
                        bgColor: readOnlyBgColor,
                      ),
                      _buildReadOnlyField(
                        label: l10n?.priorQualificationLabel ?? 'Prior Qualification',
                        value: 'Higher Secondary (Class 12 Passed)',
                        icon: Icons.school_outlined,
                        bgColor: readOnlyBgColor,
                      ),
                      _buildReadOnlyField(
                        label: l10n?.qualifyingInstitutionLabel ?? 'Qualifying Institution',
                        value: 'Govt. Tribal Higher Secondary School',
                        icon: Icons.account_balance_outlined,
                        bgColor: readOnlyBgColor,
                      ),
                      _buildReadOnlyField(
                        label: l10n?.annualFamilyIncomeLabel ?? 'Annual Family Income',
                        value: '₹1,20,000 / year (Within Limit)',
                        icon: Icons.payments_outlined,
                        bgColor: readOnlyBgColor,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Section 2: Required Information (Interactive)
                      _buildSectionTitle(l10n?.requiredInformationLabel ?? 'Required Information', primaryBrown),
                      const SizedBox(height: 4),
                      _buildSectionSubtitle(l10n?.fillRemainingDetails ?? 'Please fill in the remaining details for scholarship processing and DBT bank transfer'),
                      const SizedBox(height: 20),
                      
                      _buildInteractiveField(
                        label: l10n?.mobileNumberLabel ?? 'Mobile Number',
                        controller: _mobileController,
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      _buildInteractiveField(
                        label: l10n?.emailAddressLabel ?? 'Email Address',
                        controller: _emailController,
                        icon: Icons.mail_outline,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      _buildInteractiveField(
                        label: l10n?.currentAddressLabel ?? 'Current Address',
                        controller: _addressController,
                        icon: Icons.location_on_outlined,
                        keyboardType: TextInputType.streetAddress,
                        maxLines: 2,
                      ),
                      _buildDropdownField(
                        label: l10n?.courseYearOfStudyLabel ?? 'Course / Year of Study',
                        value: _selectedCourse,
                        items: _courses,
                        icon: Icons.school_outlined,
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedCourse = val;
                            });
                          }
                        },
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Section 3: Bank & DBT Details
                      Row(
                        children: [
                          Icon(Icons.account_balance, color: primaryBrown, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n?.bankDbtDetailsLabel ?? 'Bank & DBT Details (For Direct Benefit Transfer)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: primaryBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline, color: Color(0xFF7A3E48), size: 14),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n?.ensureAadhaarSeeded ?? 'Ensure this bank account is Aadhaar-seeded for smooth DBT disbursal.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF7A5C61),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      _buildInteractiveField(
                        label: l10n?.bankAccountNumberLabel ?? 'Bank Account Number',
                        controller: _bankAccountController,
                        icon: Icons.account_balance_wallet_outlined,
                        keyboardType: TextInputType.number,
                        isAsterisk: false,
                      ),
                      _buildInteractiveField(
                        label: l10n?.confirmBankAccountNumberLabel ?? 'Confirm Bank Account Number',
                        controller: _confirmBankAccountController,
                        icon: Icons.check_circle_outline,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your bank account number';
                          }
                          if (value != _bankAccountController.text) {
                            return 'Account numbers do not match';
                          }
                          return null;
                        },
                      ),
                      _buildInteractiveField(
                        label: l10n?.ifscCodeLabel ?? 'IFSC Code',
                        controller: _ifscController,
                        icon: Icons.qr_code_outlined,
                        isAsterisk: false,
                      ),
                      _buildInteractiveField(
                        label: l10n?.bankNameLabel ?? 'Bank Name',
                        controller: _bankNameController,
                        icon: Icons.account_balance_outlined,
                        trailingText: l10n?.autoDetectedLabel ?? 'AUTO-DETECTED',
                      ),
                      _buildInteractiveField(
                        label: l10n?.accountHolderNameLabel ?? 'Account Holder Name',
                        controller: _accountHolderController,
                        icon: Icons.person_outline,
                        subtext: l10n?.mustMatchStudentName ?? 'Must match student name exactly as verified above',
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Footer Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _submitForm,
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
                                l10n?.saveAndContinueLabel ?? 'Save & Continue',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.verified_user_outlined, size: 14, color: Color(0xFF7A3E48)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n?.infoVerifiedUnderNationalTribal ?? 'Information verified under National Tribal Digital Framework • Bank details protected by NPCI DBT protocols',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF7A5C61),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, l10n),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations? l10n, Color primaryBrown) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: primaryBrown),
                onPressed: () => Navigator.pop(context),
              ),
              Icon(Icons.account_balance, color: primaryBrown, size: 22),
              const SizedBox(width: 8),
              Text(
                l10n?.navApplications ?? 'Applied',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryBrown,
                ),
              ),
            ],
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primaryBrown,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.person, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepOverline(AppLocalizations? l10n, Color primaryBrown) {
    return Row(
      children: [
        Icon(Icons.assignment_outlined, size: 14, color: primaryBrown),
        const SizedBox(width: 6),
        Text(
          l10n?.step2Of4ScholarVerification ?? 'STEP 2 OF 4 • SCHOLAR VERIFICATION',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: primaryBrown,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: color,
      ),
    );
  }

  Widget _buildSectionSubtitle(String subtitle) {
    return Text(
      subtitle,
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFF7A5C61),
        height: 1.3,
      ),
    );
  }

  // Pre-filled Read-only Fields
  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
    required Color bgColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF36151C),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: const Color(0xFF7A3E48)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF36151C),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Interactive Form Fields
  Widget _buildInteractiveField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isAsterisk = true,
    int maxLines = 1,
    String? trailingText,
    String? subtext,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF36151C),
                ),
              ),
              Text(
                isAsterisk ? ' *' : ' ^',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD32F2F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF36151C),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFBE9EB),
              prefixIcon: Icon(icon, size: 18, color: const Color(0xFF7A3E48)),
              suffixIcon: trailingText != null
                  ? Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            trailingText,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF7A3E48),
                            ),
                          ),
                        ],
                      ),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF7A3E48), width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
              ),
            ),
            validator: validator ??
                (value) {
                  if (value == null || value.isEmpty) {
                    return 'This field is required';
                  }
                  return null;
                },
          ),
          if (subtext != null) ...[
            const SizedBox(height: 6),
            Text(
              subtext,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF7A5C61),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF36151C),
                ),
              ),
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD32F2F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            isExpanded: true,
            value: value,
            icon: const Icon(Icons.keyboard_arrow_down, size: 20, color: Color(0xFF7A3E48)),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFBE9EB),
              prefixIcon: Icon(icon, size: 18, color: const Color(0xFF7A3E48)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF7A3E48), width: 1.5),
              ),
            ),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF36151C),
            ),
            selectedItemBuilder: (context) => items
                .map((item) => Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF36151C),
                        ),
                      ),
                    ))
                .toList(),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: onChanged,
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Please select an option';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, AppLocalizations? l10n) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5D5D8))),
      ),
      child: BottomNavigationBar(
        currentIndex: 1, // Applied tab
        onTap: (index) {
          if (index != 1) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF7A3E48),
        unselectedItemColor: const Color(0xFF7A5C61),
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
            icon: const Icon(Icons.check_circle_outline),
            activeIcon: const Icon(Icons.check_circle),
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
