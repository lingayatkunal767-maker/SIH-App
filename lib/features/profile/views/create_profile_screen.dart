import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _emailController = TextEditingController();
  String _selectedGender = 'Male';
  String _selectedState = 'Maharashtra';
  String _selectedDistrict = 'Nandurbar';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E1E1E),
            ),
          ),
          if (isRequired)
            const Text(
              ' *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD32F2F),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String value, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF1E1E1E),
            ),
          ),
          Icon(
            icon,
            color: const Color(0xFF757575),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF757575)),
          isExpanded: true,
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF1E1E1E),
          ),
          onChanged: onChanged,
          items: items.map<DropdownMenuItem<String>>((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTextField(String hintText, TextEditingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 15),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDFBF7),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF5D3F2E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n?.createProfile ?? 'Create Profile',
          style: const TextStyle(
            color: Color(0xFF1E1E1E),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: const Color(0xFF5D3F2E),
              radius: 16,
              child: const Icon(Icons.person_outline, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.yourDetails ?? 'Your Details',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1E1E),
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n?.verifyProfileInfo ?? 'Verify and complete your profile information',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF757575),
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    _buildLabel(l10n?.fullName ?? 'Full Name', isRequired: true),
                    _buildReadOnlyField('Rahul Gavit', Icons.lock_outline),
                    const SizedBox(height: 20),
                    
                    _buildLabel(l10n?.dateOfBirth ?? 'Date of Birth', isRequired: true),
                    _buildReadOnlyField('14 / 08 / 2005', Icons.calendar_today_outlined),
                    const SizedBox(height: 20),
                    
                    _buildLabel(l10n?.gender ?? 'Gender', isRequired: true),
                    _buildDropdown(_selectedGender, ['Male', 'Female', 'Other'], (value) {
                      if (value != null) setState(() => _selectedGender = value);
                    }),
                    const SizedBox(height: 20),
                    
                    _buildLabel(l10n?.mobileNumber ?? 'Mobile Number', isRequired: true),
                    _buildReadOnlyField('+91 98765 43210', Icons.lock_outline),
                    const SizedBox(height: 20),
                    
                    _buildLabel(l10n?.emailAddress ?? 'Email Address'),
                    _buildTextField(l10n?.enterEmailAddress ?? 'Enter email address', _emailController),
                    const SizedBox(height: 20),
                    
                    _buildLabel(l10n?.stateTitle ?? 'State', isRequired: true),
                    _buildDropdown(_selectedState, ['Maharashtra', 'Gujarat', 'Karnataka'], (value) {
                      if (value != null) setState(() => _selectedState = value);
                    }),
                    const SizedBox(height: 20),
                    
                    _buildLabel(l10n?.districtTitle ?? 'District', isRequired: true),
                    _buildDropdown(_selectedDistrict, ['Nandurbar', 'Dhule', 'Jalgaon'], (value) {
                      if (value != null) setState(() => _selectedDistrict = value);
                    }),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to next screen
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D4C41),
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
                        l10n?.continueButton ?? 'Continue',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
