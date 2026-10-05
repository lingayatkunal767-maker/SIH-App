import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/payment.dart';

class PaymentDetailsScreen extends StatefulWidget {
  final StudentModel? student;
  final ApplicationModel? application;
  final DisbursementModel? disbursement;
  final String? applicationId;

  const PaymentDetailsScreen({
    super.key,
    this.student,
    this.application,
    this.disbursement,
    this.applicationId,
  });

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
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
  DisbursementModel? _disbursement;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _student = widget.student;
    _application = widget.application;
    _disbursement = widget.disbursement;

    if (_student == null || _application == null) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final s = _student ?? await SupabaseService.fetchStudent();
      final apps = await SupabaseService.fetchApplications(studentId: s?.id);
      ApplicationModel? app = _application;
      if (app == null) {
        if (widget.applicationId != null) {
          app = apps.where((a) => a.id == widget.applicationId).firstOrNull ?? (apps.isNotEmpty ? apps.first : null);
        } else {
          app = apps.isNotEmpty ? apps.first : null;
        }
      }
      DisbursementModel? disb = _disbursement;
      if (disb == null && (app != null || widget.applicationId != null)) {
        final targetId = app?.id ?? widget.applicationId!;
        final disbs = await SupabaseService.fetchDisbursements(targetId);
        if (disbs.isNotEmpty) disb = disbs.first;
      }

      if (mounted) {
        setState(() {
          _student = s;
          _application = app;
          _disbursement = disb;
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
    final casteCategory = _student?.casteTribe ?? 'ST';
    final appStatus = (_application?.status ?? 'Under Verification').toLowerCase();
    final isDisbursed = appStatus == 'disbursed' || _disbursement != null;
    final isSanctioned = appStatus == 'sanctioned';

    final schemeName = _application?.schemeName ?? 'Pre-Matric Scholarship for ST Students';
    final academicYear = _application?.academicYear ?? 'AY 2024–25';
    final courseName = _application?.courseName ?? 'Class X';
    final appId = _application?.id ?? 'MOTA-24-08172';
    final bankName = _application?.bankName ?? 'State Bank of India';
    final accountMasked = _application?.accountNumberMasked ?? '•••• 1234';

    final double amountValue = _disbursement != null
        ? _disbursement!.amount
        : (_application?.sanctionedAmount ?? 20000);
    final String amountStr = '₹${amountValue.toInt()}';

    final paymentDate = _disbursement != null && _disbursement!.settledAt != null
        ? _formatDate(_disbursement!.settledAt!)
        : (_application?.submittedAt != null ? _formatDate(_application!.submittedAt!) : '24 Sep 2026');

    final utrNumber = _disbursement?.utrNumber ??
        (_application != null ? 'PFMS${_application!.id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}' : 'UTR20260924MOTA982143');
    final pfmsRef = _disbursement?.id != null
        ? 'PFMS-${_disbursement!.id.substring(0, _disbursement!.id.length > 8 ? 8 : _disbursement!.id.length).toUpperCase()}'
        : 'PFMS-ST-8829104';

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
                                  'Payments',
                                  style: TextStyle(
                                    color: _brown,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    studentName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: _textDark,
                                    ),
                                  ),
                                  Text(
                                    '$casteCategory SCHOLAR',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: _textMid,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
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
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Title
                      const Text(
                        'Payment Details',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: _textDark,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Main Details Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isDisbursed ? _greenBg : (isSanctioned ? _orangeBg : const Color(0xFFF0EBE6)),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.circle,
                                        size: 8,
                                        color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _brown),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        isDisbursed
                                            ? 'DISBURSED & CREDITED'
                                            : (isSanctioned ? 'SANCTIONED & APPROVED' : 'UNDER VERIFICATION'),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _brown),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  academicYear,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: _textMid,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'SANCTIONED AMOUNT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _textMid,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  amountStr,
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    color: _textDark,
                                    fontFamily: 'serif',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle, size: 14, color: _greenText),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'Zero deductions',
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
                            const SizedBox(height: 16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.verified_outlined, color: _brown, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isDisbursed
                                        ? 'Directly credited via Aadhaar Payment\nBridge (APBS) to $bankName'
                                        : 'Verified for direct institutional transfer via Aadhaar Payment Bridge',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: _textMid,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _softPeach,
                                borderRadius: BorderRadius.circular(8),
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
                                              'SCHEME PROGRAM',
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
                                                color: _brown,
                                                height: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _cardBg,
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: _borderColor),
                                        ),
                                        child: Text(
                                          courseName.toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: _textDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Application ID',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _textMid,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(text: appId));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Copied to clipboard')),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _cardBg,
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: _borderColor),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  appId,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: _brown,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(Icons.copy, size: 12, color: _brown),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Banking Ledger Title
                      const Text(
                        'Banking Ledger',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Banking Ledger List
                      Container(
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Column(
                          children: [
                            _buildLedgerRow(
                              icon: Icons.check_circle_outline,
                              label: 'Payment Status',
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isDisbursed ? _greenBg : (isSanctioned ? _orangeBg : _softPeach),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 6,
                                      color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _brown),
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        isDisbursed
                                            ? 'Credited to Account'
                                            : (isSanctioned ? 'Sanctioned by Ministry' : 'Under Verification'),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isDisbursed ? _greenText : (isSanctioned ? _orangeText : _brown),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 1, color: _borderColor),
                            _buildLedgerRow(
                              icon: Icons.calendar_today_outlined,
                              label: 'Disbursement Date',
                              trailing: Text(
                                paymentDate,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),
                            ),
                            const Divider(height: 1, color: _borderColor),
                            _buildLedgerRow(
                              icon: Icons.account_balance_outlined,
                              label: 'Credited Bank',
                              trailing: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    bankName,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: _textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'A/C $accountMasked\n(Aadhaar Seeded)',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: _textMid,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1, color: _borderColor),
                            _buildLedgerRow(
                              icon: Icons.receipt_long_outlined,
                              label: 'UTR Transaction ID',
                              trailing: GestureDetector(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: utrNumber));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Copied to clipboard')),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _softPeach,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          utrNumber,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: _brown,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.copy, size: 10, color: _brown),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const Divider(height: 1, color: _borderColor),
                            _buildLedgerRow(
                              icon: Icons.receipt_outlined,
                              label: 'PFMS Reference',
                              trailing: Text(
                                pfmsRef,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Back Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                          label: const Text(
                            'Back to Payments',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _brown,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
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

  Widget _buildLedgerRow({
    required IconData icon,
    required String label,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Icon(icon, color: _textMid, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _textMid,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing,
            ),
          ),
        ],
      ),
    );
  }
}

