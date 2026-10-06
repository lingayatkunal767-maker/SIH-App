import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/payment.dart';
import 'package:sih_app/features/payments/views/payment_details_screen.dart';
import 'package:sih_app/features/payments/views/receipt_screen.dart';

class PaymentHistoryScreen extends StatefulWidget {
  final StudentModel? student;
  final ApplicationModel? application;
  final List<DisbursementModel>? disbursements;

  const PaymentHistoryScreen({
    super.key,
    this.student,
    this.application,
    this.disbursements,
  });

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _borderColor = Color(0xFFEDE0D6);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textMid = Color(0xFF757575);
  static const Color _green = Color(0xFF10B981);
  static const Color _lightGreen = Color(0xFFD1FAE5);
  static const Color _lightBrownBg = Color(0xFFEBE0D6);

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
    final schemeName = _application?.schemeName ?? 'Pre-Matric Scholarship';
    final academicYear = _application?.academicYear ?? 'AY 2024–25';
    final collegeName = _application?.collegeInstitute ?? _student?.collegeName ?? 'Govt. Tribal College, Nandurbar';
    final accountMasked = _application?.accountNumberMasked ?? '•••• 1234';

    final double activeAmount = _disbursements.isNotEmpty
        ? _disbursements.first.amount
        : (_application?.sanctionedAmount ?? 20000);
    final String activeAmountStr = '₹${activeAmount.toInt()}';

    final paymentDate = _disbursements.isNotEmpty && _disbursements.first.settledAt != null
        ? _formatDate(_disbursements.first.settledAt!)
        : (_application?.submittedAt != null ? _formatDate(_application!.submittedAt!) : '24 Sep 2026');

    final txnId = _disbursements.isNotEmpty
        ? (_disbursements.first.utrNumber ?? 'TXN240929001')
        : 'TXN240929001';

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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: const Icon(Icons.arrow_back, color: _textDark, size: 24),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'MINISTRY OF TRIBAL AFFAIRS',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: _textMid,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    'Payments',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: _textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            width: 40,
                            height: 40,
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

                      // Title Section
                      const Text(
                        'Payment History',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: _textDark,
                          fontFamily: 'serif',
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'View your scholarship payments and college fee\npayments',
                        style: TextStyle(
                          fontSize: 14,
                          color: _textMid,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Current Academic Year Timeline
                      _buildTimelineHeader(academicYear),
                      const SizedBox(height: 16),

                      // Live DBT Record Card
                      _buildHistoryCard(
                        header: 'DBT DIRECT BENEFIT TRANSFER',
                        status: _disbursements.isNotEmpty ? 'Received' : (_application?.status == 'Sanctioned' ? 'Sanctioned' : 'Processing'),
                        title: schemeName,
                        amountLabel: 'SCHOLARSHIP AMOUNT',
                        amount: activeAmountStr,
                        amountIcon: Icons.account_balance_wallet_outlined,
                        details: [
                          _DetailRow('DBT Status', _disbursements.isNotEmpty ? 'Received' : (_application?.status ?? 'Active')),
                          _DetailRow('Disbursed on', paymentDate),
                          _DetailRow('Bank Account', accountMasked),
                          if (_disbursements.isNotEmpty && _disbursements.first.utrNumber != null)
                            _DetailRow('UTR Number', _disbursements.first.utrNumber!, isCopyable: true, context: context),
                        ],
                        actionLabel: 'View Payment Details',
                        actionOnTap: () {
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
                      ),
                      const SizedBox(height: 16),

                      // College Fee Payment Card
                      _buildHistoryCard(
                        header: 'COLLEGE FEE PAYMENT',
                        status: 'Paid',
                        title: collegeName,
                        amountLabel: 'AMOUNT PAID',
                        amount: activeAmountStr,
                        amountIcon: Icons.description_outlined,
                        details: [
                          _DetailRow('Payment Status', 'Paid'),
                          _DetailRow('Paid on', paymentDate),
                          _DetailRow('Transaction ID', txnId, isCopyable: true, context: context),
                        ],
                        actionLabel: 'View Receipt',
                        actionOnTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReceiptScreen(
                                student: _student,
                                application: _application,
                                amount: activeAmount,
                                collegeName: collegeName,
                                paymentMethod: 'UPI (${_student?.email ?? "rahulgavit@okhdfcbank"})',
                                transactionId: txnId,
                                paymentDate: '$paymentDate, 10:30 AM',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 32),

                      // Previous AY 2023-24 Timeline
                      _buildTimelineHeader('AY 2023–24'),
                      const SizedBox(height: 16),
                      
                      _buildHistoryCard(
                        header: 'DBT DIRECT BENEFIT TRANSFER',
                        status: 'Received',
                        title: 'Post-Matric Scholarship',
                        amountLabel: 'SCHOLARSHIP AMOUNT',
                        amount: '₹35,000',
                        amountIcon: Icons.account_balance_wallet_outlined,
                        details: [
                          _DetailRow('DBT Status', 'Received'),
                          _DetailRow('Received on', '12 Aug 2025'),
                          _DetailRow('Bank Account', accountMasked),
                        ],
                        actionLabel: 'View Payment Details',
                        actionOnTap: () {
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
                      ),
                      const SizedBox(height: 16),

                      _buildHistoryCard(
                        header: 'COLLEGE DISBURSEMENT',
                        status: 'Paid',
                        title: 'College Fee Payment',
                        amountLabel: 'AMOUNT PAID',
                        amount: '₹35,000',
                        amountIcon: Icons.description_outlined,
                        details: [
                          _DetailRow('Payment Status', 'Paid'),
                          _DetailRow('Transaction ID', 'TXN230812009', isCopyable: true, context: context),
                        ],
                        actionLabel: 'View Receipt',
                        actionOnTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReceiptScreen(
                                student: _student,
                                application: _application,
                                amount: 35000,
                                collegeName: collegeName,
                                paymentMethod: 'Bank Transfer (Aadhaar Seeded)',
                                transactionId: 'TXN230812009',
                                paymentDate: '12 Aug 2025, 11:15 AM',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 32),

                      // Footer Text
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.lock_outline, color: _textMid, size: 14),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '256-bit encrypted institutional transfer via National\nScholarship Portal',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: _textMid,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildTimelineHeader(String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _lightBrownBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.calendar_today_outlined, size: 12, color: _brown),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _brown,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Divider(color: _borderColor, height: 1)),
      ],
    );
  }

  Widget _buildHistoryCard({
    required String header,
    required String status,
    required String title,
    required String amountLabel,
    required String amount,
    required IconData amountIcon,
    required List<_DetailRow> details,
    required String actionLabel,
    VoidCallback? actionOnTap,
  }) {
    return Container(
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
              Text(
                header,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: _textMid,
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _lightGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 6, color: _green),
                    const SizedBox(width: 4),
                    Text(
                      status,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _softPeach,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      amountLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _textMid,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      amount,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: _brown,
                        fontFamily: 'serif',
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _lightBrownBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(amountIcon, color: _brown, size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...details.map((detail) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    detail.label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _textMid,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        detail.value,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      if (detail.isCopyable) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            if (detail.context != null) {
                              Clipboard.setData(ClipboardData(text: detail.value));
                              ScaffoldMessenger.of(detail.context!).showSnackBar(
                                const SnackBar(content: Text('Copied to clipboard')),
                              );
                            }
                          },
                          child: const Icon(Icons.copy, size: 12, color: _textMid),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          const Divider(height: 1, color: _borderColor),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: actionOnTap ?? () {},
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _brown,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward, size: 14, color: _brown),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow {
  final String label;
  final String value;
  final bool isCopyable;
  final BuildContext? context;

  _DetailRow(this.label, this.value, {this.isCopyable = false, this.context});
}
