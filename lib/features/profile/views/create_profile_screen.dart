import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/documents/views/document_provisioning_screen.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';
import 'package:intl/intl.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController(text: "Rahul Dilip Gavit");
  final _dobController = TextEditingController(text: "14/08/2005");
  final _mobileController = TextEditingController(text: "98231 40582");
  final _emailController = TextEditingController();
  final _addressController = TextEditingController(text: "Plot 42, Adivasi Vikas Colony, Navapur Road");
  
  String? _selectedGender = "Male";
  String? _selectedState = "Maharashtra";
  String? _selectedDistrict = "Nandurbar";

  bool _isMobileVerified = false;
  bool _isEmailVerified = false;

  @override
  void initState() {
    super.initState();
    GlobalJagoFab.hide();
    _loadDigiLockerProfile();
  }

  Future<void> _loadDigiLockerProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('student_name');
    final dob = prefs.getString('student_dob');
    final mobile = prefs.getString('student_mobile');
    final state = prefs.getString('student_state');
    final district = prefs.getString('student_district');
    final gender = prefs.getString('student_gender');

    if (mounted) {
      setState(() {
        if (name != null && name.isNotEmpty) _nameController.text = name;
        if (dob != null && dob.isNotEmpty) _dobController.text = dob;
        if (mobile != null && mobile.isNotEmpty) _mobileController.text = mobile;
        if (state != null && state.isNotEmpty) _selectedState = state;
        if (district != null && district.isNotEmpty) _selectedDistrict = district;
        if (gender != null && gender.isNotEmpty) _selectedGender = gender;
        if (prefs.getBool('is_digilocker_verified') == true) {
          _isMobileVerified = true;
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 8, 14),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4B2127),
              onPrimary: Colors.white,
              onSurface: Color(0xFF36151C),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _verifyOTP(String type) {
    final l10n = AppLocalizations.of(context);
    String otp = '';
    
    // Simulate sending OTP
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n?.otpSentSuccess ?? 'OTP sent successfully!'), backgroundColor: const Color(0xFF4B2127)),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF5F6),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n?.enterOtpTitle ?? 'Enter OTP',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF36151C)),
              ),
              const SizedBox(height: 8),
              Text(
                l10n?.enterOtpDesc ?? 'Please enter the 4-digit OTP sent to your device.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              ),
              const SizedBox(height: 24),
              TextField(
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 4,
                style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  counterText: "",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF4B2127), width: 2)),
                ),
                onChanged: (val) {
                  otp = val;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4B2127),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (otp.length == 4) {
                      Navigator.pop(context);
                      setState(() {
                        if (type == 'mobile') _isMobileVerified = true;
                        if (type == 'email') _isEmailVerified = true;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n?.otpVerifiedSuccess ?? 'Verified successfully!'), backgroundColor: const Color(0xFF4B2127)),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n?.otpVerificationFailed ?? 'Invalid OTP. Please try again.'), backgroundColor: const Color(0xFF36151C)),
                      );
                    }
                  },
                  child: Text(l10n?.verifyBtn ?? 'Verify', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildLabelRow(String text, String? trailingText, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF36151C),
                ),
              ),
              if (isRequired)
                const Text(
                  ' *',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4B2127), // Deep red/maroon for asterisks
                  ),
                ),
            ],
          ),
          if (trailingText != null)
            Text(
              trailingText,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    IconData? suffixIcon,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Color? backgroundColor,
    bool isMultiline = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        validator: validator,
        maxLines: isMultiline ? 3 : 1,
        style: const TextStyle(fontSize: 14, color: Color(0xFF36151C), fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          suffixIcon: suffixIcon != null
              ? Icon(suffixIcon, color: const Color(0xFF4B2127), size: 20)
              : null,
        ),
      ),
    );
  }
  
  Widget _buildVerifiableTextField({
    required AppLocalizations? l10n,
    required String label,
    required TextEditingController controller,
    required String hintText,
    required bool isVerified,
    required VoidCallback onVerifyTap,
    String? typePrefix,
    IconData? lockIcon,
    String? topTrailingText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF36151C),
                ),
              ),
              if (topTrailingText != null && !isVerified)
                Text(
                  topTrailingText,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                GestureDetector(
                  onTap: isVerified ? null : onVerifyTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isVerified ? const Color(0xFFFBE9EB) : const Color(0xFF4B2127),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        if (isVerified)
                          const Icon(Icons.check_circle_outline, size: 10, color: Color(0xFF4B2127)),
                        if (isVerified) const SizedBox(width: 4),
                        Text(
                          isVerified ? (l10n?.verifiedViaOtp ?? 'Verified via OTP') : (l10n?.verifyViaOtp ?? 'Verify via OTP'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isVerified ? const Color(0xFF4B2127) : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isVerified ? const Color(0xFFFBE9EB) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isVerified ? Colors.transparent : Colors.transparent), // Flat look like image
          ),
          child: Row(
            children: [
              if (typePrefix != null)
                Container(
                  margin: const EdgeInsets.only(left: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8DF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(typePrefix, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF4B2127))),
                ),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  readOnly: isVerified,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF36151C), fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (lockIcon != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Icon(lockIcon, color: const Color(0xFF36151C), size: 16),
                )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String hintText,
    required ValueChanged<String?> onChanged,
    String? Function(String?)? validator,
  }) {
    List<String> dropdownItems = List.from(items);
    if (value != null && value.isNotEmpty && !dropdownItems.contains(value)) {
      dropdownItems.add(value);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          value: value,
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF36151C)),
          isExpanded: true,
          decoration: const InputDecoration(border: InputBorder.none),
          hint: Text(hintText, style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
          style: const TextStyle(fontSize: 14, color: Color(0xFF36151C), fontWeight: FontWeight.w500),
          onChanged: onChanged,
          validator: validator,
          items: dropdownItems.map<DropdownMenuItem<String>>((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const DocumentProvisioningScreen(isFromCreateAccount: true)), 
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F6),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back, color: Color(0xFF4B2127)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4B2127),
                            ),
                          ),
                          Text(
                            l10n?.govtOfIndia ?? 'Government of India',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          Text(
                            l10n?.scholarIdentity ?? 'Scholar Identity',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF36151C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE9EB),
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 22,
                        height: 22,
                        color: const Color(0xFF36151C),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Logo
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBE9EB),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/app_logo.png',
                                  width: 40,
                                  height: 40,
                                  color: const Color(0xFF36151C),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                                color: Color(0xFF36151C),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n?.govtOfIndia ?? 'Government of India',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Title
                      Center(
                        child: Text(
                          l10n?.createYourProfileTitle ?? 'Create Your Profile',
                          style: const TextStyle(
                            fontFamily: 'serif',
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4B2127),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          l10n?.enterBasicDetails ?? 'Enter your basic details to continue.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // e-KYC Pre-Populated Banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBE9EB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2.0),
                              child: Icon(Icons.verified_user, color: Color(0xFF4B2127), size: 16),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n?.eKycPrePopulated ?? 'e-KYC Pre-Populated',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF36151C),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n?.identityVerifiedDesc ?? 'Identity verified via DigiLocker Tribal Scholar Registry. Verified fields are secured.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade700,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Form Fields
                      _buildLabelRow(l10n?.fullName ?? 'Full Name', l10n?.asInAadhaar ?? 'As in Aadhaar / Caste Certificate', isRequired: true),
                      _buildTextField(
                        controller: _nameController,
                        hintText: 'Enter full name',
                        suffixIcon: Icons.badge_outlined,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      _buildLabelRow(l10n?.dateOfBirth ?? 'Date of Birth', null, isRequired: true),
                      _buildTextField(
                        controller: _dobController,
                        hintText: 'DD/MM/YYYY',
                        suffixIcon: Icons.calendar_today_outlined,
                        readOnly: true,
                        onTap: () => _selectDate(context),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      _buildLabelRow(l10n?.gender ?? 'Gender', null, isRequired: true),
                      _buildDropdown(
                        value: _selectedGender,
                        items: ['Male', 'Female', 'Other'],
                        hintText: 'Select gender',
                        onChanged: (value) => setState(() => _selectedGender = value),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),

                      // Category (Auto-filled)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0, left: 4.0, right: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Category',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF36151C),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBE9EB),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.lock_outline, size: 10, color: Color(0xFF4B2127)),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n?.autoFilledFromVerification ?? 'Auto-filled from verification',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4B2127),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBE9EB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l10n?.stScheduledTribe ?? 'ST (Scheduled Tribe)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF36151C))),
                            const Icon(Icons.verified_outlined, size: 18, color: Color(0xFF4B2127)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildVerifiableTextField(
                        l10n: l10n,
                        label: l10n?.mobileNumber ?? 'Mobile Number',
                        controller: _mobileController,
                        hintText: l10n?.mobileNumberHint ?? '98231 40582',
                        isVerified: _isMobileVerified,
                        typePrefix: 'IN',
                        lockIcon: Icons.lock_outline,
                        onVerifyTap: () => _verifyOTP('mobile'),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildVerifiableTextField(
                        l10n: l10n,
                        label: l10n?.emailAddress ?? 'Email ID (Optional)',
                        controller: _emailController,
                        hintText: l10n?.emailHint ?? 'e.g. rahul.gavit@gmail.com',
                        isVerified: _isEmailVerified,
                        lockIcon: Icons.mail_outline,
                        topTrailingText: l10n?.forNotifications ?? 'For notifications',
                        onVerifyTap: () => _verifyOTP('email'),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildLabelRow(l10n?.stateTitle ?? 'State', null, isRequired: true),
                      _buildDropdown(
                        value: _selectedState,
                        items: ['Maharashtra', 'Gujarat', 'Karnataka'],
                        hintText: 'Select state',
                        onChanged: (value) => setState(() => _selectedState = value),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      _buildLabelRow(l10n?.districtTitle ?? 'District', null, isRequired: true),
                      _buildDropdown(
                        value: _selectedDistrict,
                        items: ['Nandurbar', 'Dhule', 'Jalgaon'],
                        hintText: 'Select district',
                        onChanged: (value) => setState(() => _selectedDistrict = value),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),

                      _buildLabelRow(l10n?.addressTitle ?? 'Address', null, isRequired: true),
                      _buildTextField(
                        controller: _addressController,
                        hintText: 'Enter your address',
                        isMultiline: true,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 32),
                      
                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4B2127),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            l10n?.saveAndContinue ?? 'Save & Continue',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          l10n?.personalizeExperienceDesc ?? 'Your profile details help us personalize your DHRITI\nexperience.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.security, size: 12, color: Color(0xFF4B2127)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n?.protectedNspProtocol ?? 'Protected by National Scholarship Portal (NSP) Protocol',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF36151C),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
