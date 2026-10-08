import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/application_documents_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sih_app/features/applications/views/digivault_selection_screen.dart';
import 'package:sih_app/features/applications/views/application_review_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';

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

  // Step 3 Controllers
  final TextEditingController _accountHolderController = TextEditingController(text: 'Rahul Dilip Gavit');
  final TextEditingController _accountNumberController = TextEditingController(text: '30924810294');
  final TextEditingController _confirmAccountNumberController = TextEditingController(text: '30924810294');
  final TextEditingController _ifscCodeController = TextEditingController(text: 'SBIN0000438');

  // Step 4 State
  String _selectedDocumentToUpload = 'Tribe / Caste Certificate';
  List<String> _uploadedDocuments = [];
  final List<String> _mandatoryDocs = [
    'Tribe / Caste Certificate',
    'Income Certificate',
    'HSC Marksheet',
    'Bank Passbook'
  ];

  @override
  void initState() {
    super.initState();
    final student = SupabaseService.currentStudent;
    if (student != null) {
      _accountHolderController.text = student.fullName;
      if (student.phone.isNotEmpty) _mobileController.text = student.phone;
      if (student.email != null && student.email!.isNotEmpty) _emailController.text = student.email!;
      if (student.state.isNotEmpty) _state = student.state;
      if (student.casteTribe.isNotEmpty) _tribe = student.casteTribe;
      if (student.currentInstituteId != null && student.currentInstituteId!.isNotEmpty) {
        _collegeController.text = student.currentInstituteId!;
      }
      if (student.gender.isNotEmpty) {
        _gender = student.gender.toLowerCase().contains('female') ? 'Female' : 'Male';
      }
    }
  }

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

    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _confirmAccountNumberController.dispose();
    _ifscCodeController.dispose();
    super.dispose();
  }

  Future<void> _uploadDocument(String source) async {
    String docToUpload = _selectedDocumentToUpload;

    if (_uploadedDocuments.contains(docToUpload)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Document already uploaded!'),
          backgroundColor: const Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    if (source == 'Phone') {
      final ImagePicker picker = ImagePicker();
      final XFile? file = await picker.pickMedia();

      if (file != null) {
        setState(() {
          _uploadedDocuments.add(docToUpload);
        });
        _showSuccessSnackBar('$docToUpload uploaded successfully from Phone');
      }
    } else if (source == 'DigiVault') {
      final bool? result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => DigivaultSelectionScreen(documentTitle: docToUpload)),
      );

      if (result == true) {
        setState(() {
          _uploadedDocuments.add(docToUpload);
        });
        _showSuccessSnackBar('$docToUpload linked securely from DigiVault');
      }
    } else {
      // Simulation for DigiLocker as requested
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const CircularProgressIndicator(color: Color(0xFF4B2127)),
              const SizedBox(width: 16),
              const Expanded(child: Text('Connecting to DigiLocker...', style: TextStyle(fontWeight: FontWeight.w500))),
            ],
          ),
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.pop(context);
        setState(() {
          _uploadedDocuments.add(docToUpload);
        });
        _showSuccessSnackBar('$docToUpload fetched securely from DigiLocker');
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteDocument(String doc) {
    setState(() {
      _uploadedDocuments.remove(doc);
    });
  }

  void _viewDocument(String doc) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Viewing $doc...'),
        backgroundColor: const Color(0xFF36151C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_currentStep == 4 && _uploadedDocuments.length < 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please upload all 4 mandatory documents.'),
            backgroundColor: const Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            margin: const EdgeInsets.all(16),
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Details saved successfully'),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );

      if (_currentStep < 4) {
        setState(() {
          _currentStep++;
        });
      } else if (_currentStep == 4) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ApplicationReviewScreen(
              studentName: _accountHolderController.text.isNotEmpty
                  ? _accountHolderController.text
                  : (SupabaseService.currentStudent?.fullName ?? 'Rahul Gavit'),
              mobile: _mobileController.text,
              email: _emailController.text,
              courseName: _currentCourse,
              institute: _collegeController.text.isNotEmpty
                  ? _collegeController.text
                  : 'Govt. Tribal College of Engineering & Technology',
              bankName: _ifscCodeController.text.toUpperCase().startsWith('SBIN')
                  ? 'State Bank of India'
                  : 'Bank of India',
              accountNumber: _accountNumberController.text,
              ifscCode: _ifscCodeController.text,
              uploadedDocuments: _uploadedDocuments,
            ),
          ),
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
    final primaryRed = const Color(0xFF4B2127);
    final textDark = const Color(0xFF36151C);
    final textMid = const Color(0xFF4B2127);
    final softPink = const Color(0xFFFBE9EB);
    
    String title = 'Personal Details';
    if (_currentStep == 2) title = 'Education Details';
    if (_currentStep == 3) title = 'Bank Details';
    if (_currentStep == 4) title = 'Documents';
    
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'STEP $_currentStep OF 4 · ${title.toUpperCase()}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: textMid,
                            letterSpacing: 0.5,
                          ),
                        ),
                        if (_currentStep == 4)
                          Text(
                            'Next: Review & Submit',
                            style: TextStyle(fontSize: 10, color: textMid),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (_currentStep == 1) _buildPersonalDetails(l10n, primaryRed, textDark, textMid, softPink),
                    if (_currentStep == 2) _buildEducationDetails(l10n, primaryRed, textDark, textMid, softPink),
                    if (_currentStep == 3) _buildBankDetails(l10n, primaryRed, textDark, textMid, softPink),
                    if (_currentStep == 4) _buildDocumentsStep(l10n, primaryRed, textDark, textMid, softPink),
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
                if (_currentStep > 1) ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _goBack,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: softPink,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: Text(
                      _currentStep == 4 ? 'Review & Submit' : 'Save & Next',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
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

  Widget _buildBankDetails(AppLocalizations? l10n, Color primaryRed, Color textDark, Color textMid, Color softPink) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Account Holder Name'),
        _buildTextField(_accountHolderController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Account Number'),
        _buildTextField(_accountNumberController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Confirm Account Number'),
        _buildTextField(_confirmAccountNumberController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('IFSC Code'),
        _buildTextField(_ifscCodeController, softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),

        _buildLabel('Bank Name'),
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
                'State Bank of India',
                style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Icon(Icons.lock_outline, color: textMid, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _buildLabel('Branch Name'),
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
                'Navapur Main Branch',
                style: TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Icon(Icons.lock_outline, color: textMid, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildDocumentsStep(AppLocalizations? l10n, Color primaryRed, Color textDark, Color textMid, Color softPink) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Select Document'),
        _buildDropdown(_mandatoryDocs, _selectedDocumentToUpload, (val) => setState(() => _selectedDocumentToUpload = val!), softPink: softPink, primaryRed: primaryRed, textDark: textDark, textMid: textMid),
        const SizedBox(height: 20),
        
        _buildUploadButton('Upload from DigiLocker', Icons.cloud_download_outlined, () => _uploadDocument('DigiLocker'), primaryRed, softPink),
        const SizedBox(height: 12),
        _buildUploadButton('Upload from DigiVault', Icons.folder_open_outlined, () => _uploadDocument('DigiVault'), primaryRed, softPink),
        const SizedBox(height: 12),
        _buildUploadButton('Upload from Phone', Icons.upload_file_outlined, () => _uploadDocument('Phone'), primaryRed, softPink),
        
        const SizedBox(height: 32),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                'Uploaded Documents',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text('${_uploadedDocuments.length} of 4 mandatory files', style: TextStyle(fontSize: 12, color: textMid)),
          ],
        ),
        const SizedBox(height: 12),
        
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: softPink,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
          ),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text('DOCUMENT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5))),
              Expanded(flex: 1, child: Text('STATUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5))),
              Expanded(flex: 1, child: Align(alignment: Alignment.centerRight, child: Text('ACTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textMid, letterSpacing: 0.5)))),
            ],
          ),
        ),
        // Table Body
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: softPink),
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
          ),
          child: _uploadedDocuments.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(child: Text('No documents uploaded yet.', style: TextStyle(color: textMid, fontSize: 12))),
              )
            : Column(
                children: _uploadedDocuments.map((doc) => _buildDocumentRow(doc, primaryRed, textDark, softPink)).toList(),
              ),
        ),
        
        const SizedBox(height: 24),
        
        // Verification ready card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: softPink, borderRadius: BorderRadius.circular(12)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.verified_user_outlined, color: primaryRed, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Auto-verification Ready', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark)),
                    const SizedBox(height: 4),
                    Text('All documents are verified against the DigiLocker and State Caste Scrutiny DB.', style: TextStyle(fontSize: 12, color: textMid)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildUploadButton(String label, IconData icon, VoidCallback onTap, Color primaryRed, Color softPink) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: softPink,
          border: Border.all(color: primaryRed.withOpacity(0.2)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: primaryRed, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(color: primaryRed, fontSize: 14, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentRow(String title, Color primaryRed, Color textDark, Color softPink) {
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: softPink))),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(Icons.insert_drive_file_outlined, color: textDark, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => _viewDocument(title),
                    child: Text(
                      title.replaceAll(' / Caste ', ' '), // Simplify names for table display like in image
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textDark, decoration: TextDecoration.underline),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(color: softPink, borderRadius: BorderRadius.circular(12)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: primaryRed, size: 10),
                    const SizedBox(width: 4),
                    Text('Uploaded', style: TextStyle(fontSize: 9, color: primaryRed, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => _deleteDocument(title),
                child: Text('Delete', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primaryRed)),
              ),
            ),
          ),
        ],
      ),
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
    List<String> dropdownItems = List.from(items);
    if (value.isNotEmpty && !dropdownItems.contains(value)) {
      dropdownItems.add(value);
    }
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
      items: dropdownItems.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildStepper(AppLocalizations? l10n, Color primaryRed, Color textMid, Color softPink) {
    Color completedColor = const Color(0xFF388E3C);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepItem('1', 'Personal', _currentStep == 1, _currentStep > 1, primaryRed, completedColor, textMid, softPink),
        Expanded(child: _buildStepDivider(_currentStep > 1 ? completedColor : softPink)),
        _buildStepItem('2', 'Education', _currentStep == 2, _currentStep > 2, primaryRed, completedColor, textMid, softPink),
        Expanded(child: _buildStepDivider(_currentStep > 2 ? completedColor : softPink)),
        _buildStepItem('3', 'Bank & DBT', _currentStep == 3, _currentStep > 3, primaryRed, completedColor, textMid, softPink),
        Expanded(child: _buildStepDivider(_currentStep > 3 ? primaryRed : softPink)),
        _buildStepItem('4', 'Documents', _currentStep == 4, _currentStep > 4, primaryRed, completedColor, textMid, softPink),
      ],
    );
  }

  Widget _buildStepItem(String number, String label, bool isActive, bool isCompleted, Color primaryRed, Color completedColor, Color textMid, Color softPink) {
    Color circleColor = isCompleted ? completedColor : (isActive ? primaryRed : Colors.white);
    Color borderColor = isCompleted ? completedColor : (isActive ? primaryRed : softPink);
    
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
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
            color: (isActive || isCompleted) ? const Color(0xFF36151C) : textMid,
            fontSize: 10,
            fontWeight: (isActive || isCompleted) ? FontWeight.bold : FontWeight.w500,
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
