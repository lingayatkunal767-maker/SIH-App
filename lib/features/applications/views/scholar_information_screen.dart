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

  int _currentStep = 1;

  // Step 1 Controllers
  final TextEditingController _dobController = TextEditingController(text: '14/08/2005');
  final TextEditingController _mobileController = TextEditingController(text: '9823140582');
  final TextEditingController _emailController = TextEditingController(text: 'rahul.gavit@gmail.com');
  final TextEditingController _addressController = TextEditingController(text: 'Plot 42, Adivasi Vikas Colony, Nandurbar,\nMaharashtra, 425412');
  
  String _gender = 'Male';
  String _tribe = 'Bhil (ST)';
  String _state = 'Maharashtra';

  // Step 2 Controllers
  final TextEditingController _instituteController = TextEditingController(text: 'Govt. Tribal Higher Secondary School, Navapur');
  final TextEditingController _percentageController = TextEditingController(text: '82.40%');
  final TextEditingController _collegeController = TextEditingController(text: 'Govt. Tribal College of Engineering & Technology');
  final TextEditingController _incomeController = TextEditingController(text: '65,000');

  String _prevQualification = 'HSC / 12th Standard';
  String _passingYear = '2023';
  String _currentCourse = 'B.Tech - Computer Engineering';
  String _yearOfStudy = '1st Year (Semester 1)';

  @override
  void dispose() {
    _dobController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    
    _instituteController.dispose();
    _percentageController.dispose();
    _collegeController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_currentStep == 1) {
        setState(() {
          _currentStep = 2;
        });
      } else if (_currentStep == 2) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ApplicationDocumentsScreen()),
        );
      }
    }
  }
  
  void _goBack() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primaryRed = const Color(0xFF7A3E48);
    final textDark = const Color(0xFF36151C);
    final textMid = const Color(0xFF7A5C61);
    final softPink = const Color(0xFFFBE9EB);
    
    String title = _currentStep == 1 ? 'Personal Details' : 'Education Details';
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          color: primaryRed,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _goBack,
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8E4B56),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.person_outline, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stepper
                    _buildStepper(l10n, primaryRed, textMid, softPink),
                    const SizedBox(height: 24),
                    
                    // Step Overline
                    Text(
                      'STEP $_currentStep OF 4 · ${title.toUpperCase()}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: textMid,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (_currentStep == 1) _buildPersonalDetails(l10n, primaryRed, textDark, textMid, softPink),
                    if (_currentStep == 2) _buildEducationDetails(l10n, primaryRed, textDark, textMid, softPink),
                  ],
                ),
              ),
            ),
          ),
          
          // Bottom Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: softPink)),
            ),
            child: Row(
              children: [
                if (_currentStep == 2) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _goBack,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: primaryRed),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: Text(
                        'Back',
                        style: TextStyle(fontWeight: FontWeight.bold, color: primaryRed, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: primaryRed,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Save & Next',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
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

  Widget _buildPersonalDetails(AppLocalizations? l10n, Color primaryRed, Color textDark, Color textMid, Color softPink) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(l10n?.fullName ?? 'Full Name'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: softPink,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rahul Dilip Gavit',
                style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Icon(Icons.lock_outline, color: textMid, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _buildLabel(l10n?.dateOfBirth ?? 'Date of Birth'),
        _buildTextField(_dobController, trailing: Icons.calendar_today_outlined, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel(l10n?.gender ?? 'Gender'),
        _buildDropdown(['Male', 'Female', 'Other'], _gender, (val) => setState(() => _gender = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Tribe / Community'),
        _buildDropdown(['Bhil (ST)', 'Gond (ST)', 'Santhal (ST)'], _tribe, (val) => setState(() => _tribe = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('State'),
        _buildDropdown(['Maharashtra', 'Gujarat', 'Madhya Pradesh'], _state, (val) => setState(() => _state = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel(l10n?.mobileNumber ?? 'Mobile Number'),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: softPink,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
              ),
              child: Text('+91', style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500)),
            ),
            Expanded(
              child: TextFormField(
                controller: _mobileController,
                style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                    borderSide: BorderSide(color: softPink, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                    borderSide: BorderSide(color: primaryRed, width: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        _buildLabel(l10n?.emailAddress ?? 'Email Address'),
        _buildTextField(_emailController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Address'),
        _buildTextField(_addressController, maxLines: 3, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildEducationDetails(AppLocalizations? l10n, Color primaryRed, Color textDark, Color textMid, Color softPink) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Previous Qualification'),
        _buildDropdown(['HSC / 12th Standard', 'SSC / 10th Standard'], _prevQualification, (val) => setState(() => _prevQualification = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),
        
        _buildLabel('School / Institute Name'),
        _buildTextField(_instituteController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),
        
        _buildLabel('Passing Year'),
        _buildDropdown(['2023', '2022', '2021'], _passingYear, (val) => setState(() => _passingYear = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Percentage / CGPA'),
        _buildTextField(_percentageController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Current Course'),
        _buildDropdown(['B.Tech - Computer Engineering', 'B.E. - Mechanical', 'B.Sc. - Physics'], _currentCourse, (val) => setState(() => _currentCourse = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Year of Study'),
        _buildDropdown(['1st Year (Semester 1)', '2nd Year', '3rd Year'], _yearOfStudy, (val) => setState(() => _yearOfStudy = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('College Name'),
        _buildTextField(_collegeController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Annual Family Income'),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: softPink,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
              ),
              child: Text('₹', style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500)),
            ),
            Expanded(
              child: TextFormField(
                controller: _incomeController,
                style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                    borderSide: BorderSide(color: softPink, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                    borderSide: BorderSide(color: primaryRed, width: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF36151C),
          ),
          children: const [
            TextSpan(
              text: ' *',
              style: TextStyle(color: Color(0xFFD32F2F)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, {IconData? trailing, int maxLines = 1, required Color softPink, required Color primaryRed, required Color textDark, required Color textMid}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        suffixIcon: trailing != null ? Icon(trailing, color: textMid, size: 20) : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: softPink, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primaryRed, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdown(List<String> items, String value, void Function(String?) onChanged, {required Color softPink, required Color primaryRed, required Color textDark, required Color textMid}) {
    return DropdownButtonFormField<String>(
      value: value,
      icon: Icon(Icons.arrow_drop_down, color: textMid),
      style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: softPink, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primaryRed, width: 1.5),
        ),
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildStepper(AppLocalizations? l10n, Color primaryRed, Color textMid, Color softPink) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepItem('1', 'Personal', _currentStep >= 1, _currentStep > 1, primaryRed, textMid, softPink),
        Expanded(child: _buildStepDivider(_currentStep > 1 ? primaryRed : softPink)),
        _buildStepItem('2', 'Education', _currentStep >= 2, _currentStep > 2, primaryRed, textMid, softPink),
        Expanded(child: _buildStepDivider(_currentStep > 2 ? primaryRed : softPink)),
        _buildStepItem('3', 'Bank & DBT', _currentStep >= 3, _currentStep > 3, primaryRed, textMid, softPink),
        Expanded(child: _buildStepDivider(_currentStep > 3 ? primaryRed : softPink)),
        _buildStepItem('4', 'Documents', _currentStep >= 4, _currentStep > 4, primaryRed, textMid, softPink),
      ],
    );
  }

  Widget _buildStepItem(String number, String label, bool isActive, bool isCompleted, Color primaryRed, Color textMid, Color softPink) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? primaryRed : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: isActive ? primaryRed : softPink, width: 2),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text(
                    number,
                    style: TextStyle(
                      color: isActive ? Colors.white : textMid,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF36151C) : textMid,
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider(Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 13.0),
      child: Container(
        height: 2,
        color: color,
      ),
    );
  }
}
