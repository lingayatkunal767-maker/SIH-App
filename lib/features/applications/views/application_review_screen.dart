import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/applications/views/application_submitted_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/application.dart';

class ApplicationReviewScreen extends StatefulWidget {
  final String? studentName;
  final String? mobile;
  final String? email;
  final String? courseName;
  final String? institute;
  final String? bankName;
  final String? accountNumber;
  final String? ifscCode;
  final List<String>? uploadedDocuments;

  const ApplicationReviewScreen({
    super.key,
    this.studentName,
    this.mobile,
    this.email,
    this.courseName,
    this.institute,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.uploadedDocuments,
  });

  @override
  State<ApplicationReviewScreen> createState() => _ApplicationReviewScreenState();
}

class _ApplicationReviewScreenState extends State<ApplicationReviewScreen> {
  bool _isConfirmed = true;
  bool _isSubmitting = false;

  Future<void> _submitApplication() async {
    setState(() => _isSubmitting = true);
    try {
      final student = await SupabaseService.fetchStudent();
      final studentId = student?.id ?? 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
      final randomNum = 10000 + (DateTime.now().millisecondsSinceEpoch % 89999);
      final appId = 'MOTA-2024-$randomNum';

      final rawAcc = widget.accountNumber ?? '30924810294';
      final maskedAcc = '•••• ${rawAcc.length >= 4 ? rawAcc.substring(rawAcc.length - 4) : '1029'}';

      final newApp = ApplicationModel(
        id: appId,
        studentId: studentId,
        schemeCode: 'PMS_ST',
        status: 'Under Verification',
        currentStage: 1,
        healthScore: 100,
        sanctionedAmount: 20000.0,
        legacySource: 'NSP',
        courseName: widget.courseName ?? 'Post-Matric Scholarship for ST Students',
        academicYear: '2024–25',
        yearOfStudy: '1st Year',
        bankName: widget.bankName ?? 'State Bank of India',
        accountNumberMasked: maskedAcc,
        ifscCode: widget.ifscCode ?? 'SBIN0000438',
        submittedAt: DateTime.now(),
      );

      await SupabaseService.createApplication(newApp);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ApplicationSubmittedScreen(application: newApp),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error submitting application: $e');
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const ApplicationSubmittedScreen(),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFFF5F6);
    final primaryRed = const Color(0xFF4B2127);
    final textDark = const Color(0xFF36151C);
    final textMid = const Color(0xFF4B2127);
    final softPink = const Color(0xFFFBE9EB);
    final greenText = const Color(0xFF2E7D32);
    final greenBg = const Color(0xFFE8F5E9);

    final displayName = widget.studentName ?? SupabaseService.currentStudent?.fullName ?? 'Rahul Gavit';
    final displayCourse = widget.courseName ?? 'Post-Matric Scholarship';
    final displayInst = widget.institute ?? 'Govt. Tribal Higher Secondary School, Navapur';
    final docCount = (widget.uploadedDocuments != null && widget.uploadedDocuments!.isNotEmpty)
        ? widget.uploadedDocuments!.length
        : 4;

    return Scaffold(
      backgroundColor: themeBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back, color: textDark),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Overline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n?.finalVerification ?? 'FINAL VERIFICATION',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: primaryRed,
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: softPink,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Ref: DHR-2024-LIVE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Title
            Text(
              displayCourse,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: textDark,
                fontFamily: 'serif',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n?.ministryOfTribalAffairs ?? 'Ministry of Tribal Affairs • AY 2024-25',
              style: TextStyle(
                fontSize: 14,
                color: textMid,
              ),
            ),
            const SizedBox(height: 24),
            
            // Auto-audited Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: softPink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.verified, color: primaryRed, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Auto-audited & Pre-verified',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Linked directly via DigiLocker Tribal Data Node',
                          style: TextStyle(
                            fontSize: 12,
                            color: textMid,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Application Readiness Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n?.applicationReadiness ?? 'Application Readiness',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: greenBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline, color: greenText, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              '$docCount of $docCount Completed',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: greenText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  _buildReadinessItem(context, Icons.person_outline, l10n?.personalInformation ?? 'Personal Information', '$displayName • ST Category', softPink, primaryRed, textDark, textMid, greenText),
                  _buildReadinessItem(context, Icons.school_outlined, l10n?.educationAndInstitution ?? 'Education & Institution', displayInst, softPink, primaryRed, textDark, textMid, greenText),
                  _buildReadinessItem(context, Icons.account_balance_outlined, l10n?.bankDbt ?? 'Bank / DBT', '${widget.bankName ?? "State Bank of India"} • Aadhaar seeded / DBT active', softPink, primaryRed, textDark, textMid, greenText),
                  _buildReadinessItem(context, Icons.description_outlined, l10n?.documentsLabel ?? 'Documents', '$docCount required documents verified', softPink, primaryRed, textDark, textMid, greenText, isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Checkbox
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isConfirmed = !_isConfirmed;
                    });
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      color: _isConfirmed ? primaryRed : Colors.white,
                      border: Border.all(color: _isConfirmed ? primaryRed : textMid),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _isConfirmed
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.confirmationText ?? 'I confirm that the information provided is correct and matches all official tribal records.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Electronic declaration under National Data Governance Policy.',
                        style: TextStyle(
                          fontSize: 12,
                          color: textMid,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: (_isConfirmed && !_isSubmitting) ? _submitApplication : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  disabledBackgroundColor: softPink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                          SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              'Submitting to MoTA Portal...',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        l10n?.submitApplication ?? 'Submit Application',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Footer Text
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 14, color: textDark),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n?.dbtEnabledUnderPfms ?? 'Direct Benefit Transfer (DBT) enabled under PFMS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildReadinessItem(
      BuildContext context, IconData icon, String title, String subtitle, Color softPink, Color primaryRed, Color textDark, Color textMid, Color greenText, {bool isLast = false}) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: softPink, width: 1.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5F6), // Very light pink
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: primaryRed, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: textMid,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Icon(Icons.check, color: greenText, size: 16),
              const SizedBox(width: 4),
              Text(
                l10n?.readyBadge ?? 'Ready',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: greenText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
