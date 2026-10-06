import 'package:flutter/material.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/payment.dart';
import 'package:sih_app/features/payments/views/payment_details_screen.dart';

class DbtStatusScreen extends StatefulWidget {
  final StudentModel? student;
  final ApplicationModel? application;
  final List<DisbursementModel>? disbursements;

  const DbtStatusScreen({
    super.key,
    this.student,
    this.application,
    this.disbursements,
  });

  @override
  State<DbtStatusScreen> createState() => _DbtStatusScreenState();
}

class _DbtStatusScreenState extends State<DbtStatusScreen> {
  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _borderColor = Color(0xFFEDE0D6);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textMid = Color(0xFF555555);
  static const Color _greenText = Color(0xFF2E7D32);
  static const Color _greenBg = Color(0xFFE8F5E9);
  static const Color _orangeText = Color(0xFFE65100);
  static const Color _orangeBg = Color(0xFFFFF3E0);

  StudentModel? _student;
  ApplicationModel? _application;
  List<DisbursementModel> _disbursements = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _student = widget.student;
    _application = widget.application;
    _disbursements = widget.disbursements ?? [];

    if (_student == null || _application == null) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final s = _student ?? await SupabaseService.fetchStudent();
      final apps = await SupabaseService.fetchApplications(studentId: s?.id);
      final app = apps.isNotEmpty ? apps.first : null;
      final disb = app != null ? await SupabaseService.fetchDisbursements(app.id) : <DisbursementModel>[];

      if (mounted) {
        setState(() {
          _student = s;
          _application = app;
          _disbursements = disb;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final studentName = _student?.fullName ?? 'Rahul Gavit';
    final appStatus = (_application?.status ?? 'Under Verification').toLowerCase();
    final isDisbursed = appStatus == 'disbursed' || _disbursements.isNotEmpty;
    final isSanctioned = appStatus == 'sanctioned';

    final schemeName = _application?.schemeName ?? 'Pre-Matric Scholarship for ST Students';
    final academicYear = _application?.academicYear ?? 'AY 2024–25';
    final bankName = _application?.bankName ?? 'State Bank of India';
    final accountMasked = _application?.accountNumberMasked ?? '•••• 1234';

    final double amountValue = _disbursements.isNotEmpty
        ? _disbursements.first.amount
        : (_application?.sanctionedAmount ?? 20000);
    final String amountStr = '₹${amountValue.toInt()}';

    final paymentDate = _disbursements.isNotEmpty && _disbursements.first.settledAt != null
        ? _formatDate(_disbursements.first.settledAt!)
        : (_application?.submittedAt != null ? _formatDate(_application!.submittedAt!) : '24 Sep 2026');

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: _brown))
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Row(
                              children: [
                                Icon(Icons.arrow_back, color: _brown, size: 18),
                                SizedBox(width: 4),
                                Text(
                                  'Back to Payments',
                                  style: TextStyle(
                                    color: _brown,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: _borderColor, width: 2),
                              image: DecorationImage(
                                image: NetworkImage(
                                  'https://ui-avatars.com/api/?name=${Uri.encodeComponent(studentName)}&background=random',
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Header
                      const Text(
                        'DBT Status',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: _textDark,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Direct Benefit Transfer • Public Financial Management System',
                        style: TextStyle(
                          fontSize: 12,
                          color: _textMid,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Main Status Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _softPeach,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isDisbursed
                                      ? const Color(0xFF00796B)
                                      : (isSanctioned ? Colors.orange.shade700 : _brown),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  isDisbursed ? Icons.check : (isSanctioned ? Icons.assignment_turned_in : Icons.account_balance),
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isDisbursed ? _greenBg : (isSanctioned ? _orangeBg : _greenBg),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 12,
                                    color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _greenText),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isDisbursed ? 'CREDITED' : (isSanctioned ? 'SANCTIONED' : 'LINKED'),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _greenText),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isDisbursed ? 'DBT Credited' : (isSanctioned ? 'DBT Sanctioned' : 'DBT Ready'),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                                fontFamily: 'serif',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isDisbursed
                                  ? 'Scholarship payment of $amountStr has been\nsuccessfully credited to your bank account via PFMS.'
                                  : (isSanctioned
                                      ? 'Your scholarship grant has been approved and\nis queued for direct central disbursement.'
                                      : 'Your bank account is verified and ready to receive\nscholarship payments directly via PFMS.'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: _textMid,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: _softPeach,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.account_balance, color: _brown, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Aadhaar Payment Bridge System (APBS) Active\nLinked Bank: $bankName ($accountMasked)',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: _brown,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Verification Details Card
                      Container(
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: _softPeach,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.fact_check_outlined, color: _brown, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'VERIFICATION DETAILS',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: _brown,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'NPCI SYNCED',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: _brown,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildVerificationRow('Bank Account', '$bankName ($accountMasked)'),
                            const Divider(height: 1, color: _borderColor),
                            _buildVerificationRow('Account Status', 'Active & Operational'),
                            const Divider(height: 1, color: _borderColor),
                            _buildVerificationRow('DBT / Aadhaar Seeding', 'NPCI Seeded'),
                            const Divider(height: 1, color: _borderColor),
                            _buildVerificationRow('PFMS Registration', 'Verified & Validated'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Latest DBT Payment Header
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Latest DBT Payment',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                            ),
                          ),
                          Text(
                            'DISBURSEMENT REF',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _textMid,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Latest DBT Payment Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _borderColor),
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
                                      const Text(
                                        'MOTA CENTRAL DISBURSAL',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: _brown,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        schemeName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: _textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Academic Year $academicYear',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: _textMid,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isDisbursed ? _greenBg : (isSanctioned ? _orangeBg : _greenBg),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isDisbursed ? Icons.check : (isSanctioned ? Icons.hourglass_top : Icons.check),
                                        size: 12,
                                        color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _greenText),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isDisbursed ? 'Received' : (isSanctioned ? 'Sanctioned' : 'Active'),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _greenText),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _softPeach,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Disbursed Amount',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: _brown,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        amountStr,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w900,
                                          color: _textDark,
                                          fontFamily: 'serif',
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'PAYMENT DATE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: _textMid,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        paymentDate,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: _textDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(Icons.account_balance_outlined, color: _greenText, size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Credited via NPCI / Aadhaar Bridge to $accountMasked ($bankName)',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: _textMid,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // View Details Link
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaymentDetailsScreen(
                                  student: _student,
                                  application: _application,
                                  disbursement: _disbursements.isNotEmpty ? _disbursements.first : null,
                                ),
                              ),
                            );
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View Payment Details',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: _brown,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward, size: 16, color: _brown),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildVerificationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _textMid,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _greenBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline, size: 12, color: _greenText),
                SizedBox(width: 4),
                Text(
                  'Verified',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _greenText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

