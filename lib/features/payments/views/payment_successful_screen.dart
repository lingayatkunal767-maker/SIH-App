import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/features/payments/views/receipt_screen.dart';

class PaymentSuccessfulScreen extends StatelessWidget {
  final StudentModel? student;
  final ApplicationModel? application;
  final double? amount;
  final String? collegeName;
  final String? paymentMethod;
  final String? transactionId;

  const PaymentSuccessfulScreen({
    super.key,
    this.student,
    this.application,
    this.amount,
    this.collegeName,
    this.paymentMethod,
    this.transactionId,
  });

  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _borderColor = Color(0xFFEDE0D6);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textMid = Color(0xFF757575);
  static const Color _green = Color(0xFF10B981);
  static const Color _lightGreen = Color(0xFFD1FAE5);

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final studentName = student?.fullName ?? 'Rahul Gavit';
    final double amountValue = amount ?? (application?.sanctionedAmount ?? 20000);
    final String amountStr = '₹${amountValue.toInt()}';
    final academicYear = application?.academicYear ?? 'AY 2024–25';
    final resolvedCollegeName = collegeName ?? application?.collegeInstitute ?? 'Govt. Tribal College, Nandurbar';
    final txnId = transactionId ?? 'TXN${DateTime.now().millisecondsSinceEpoch.toString().substring(4)}';

    final now = DateTime.now();
    final paymentDateStr = '${now.day} ${_getMonthName(now.month)} ${now.year}';
    final formattedTime = TimeOfDay.now().format(context);

    String methodBadge = 'DBT DIRECT';
    String methodDetail = 'A/C ${application?.accountNumberMasked ?? "•••• 1234"} (${application?.bankName ?? "SBI"})';

    if (paymentMethod == 'upi') {
      methodBadge = 'UPI';
      methodDetail = student?.email ?? 'rahulgavit@okhdfcbank';
    } else if (paymentMethod == 'net_banking') {
      methodBadge = 'NET BANKING';
      methodDetail = '${application?.bankName ?? "State Bank of India"} Net Banking';
    }

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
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
                const SizedBox(height: 40),

                // Success Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      color: _green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 32),
                  ),
                ),
                const SizedBox(height: 24),

                // Title Section
                const Text(
                  'Payment Successful',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: _textDark,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your college fee payment has been completed\nsuccessfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: _textMid,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                // Transaction Summary Card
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
                          const Text(
                            'TRANSACTION SUMMARY',
                            style: TextStyle(
                              fontSize: 11,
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
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle, size: 6, color: _green),
                                SizedBox(width: 4),
                                Text(
                                  'Paid',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: _green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'AMOUNT PAID',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _textMid,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            amountStr,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: _brown,
                              fontFamily: 'serif',
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _bgColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _borderColor),
                            ),
                            child: Text(
                              academicYear,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Details List
                      _buildDetailRow('College Name', resolvedCollegeName),
                      const SizedBox(height: 16),
                      _buildDetailRow('Student Name', studentName),
                      const SizedBox(height: 16),
                      _buildDetailRow('Payment Date', paymentDateStr),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        'Payment Method',
                        methodDetail,
                        prefixWidget: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _softPeach,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: _borderColor),
                          ),
                          child: Text(
                            methodBadge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _brown,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        'Transaction ID',
                        txnId,
                        isCopyable: true,
                        context: context,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Receipt Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _softPeach,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.description_outlined, color: _brown, size: 24),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Receipt Generated',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Your college fee receipt is ready.',
                              style: TextStyle(
                                fontSize: 13,
                                color: _textMid,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReceiptScreen(
                            student: student,
                            application: application,
                            amount: amountValue,
                            collegeName: resolvedCollegeName,
                            paymentMethod: '$methodBadge ($methodDetail)',
                            transactionId: txnId,
                            paymentDate: '$paymentDateStr, $formattedTime',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brown,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.download_outlined, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'View Receipt',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _brown, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.transparent,
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _brown,
                      ),
                    ),
                  ),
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

  Widget _buildDetailRow(
    String label,
    String value, {
    Widget? prefixWidget,
    bool isCopyable = false,
    BuildContext? context,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: _textMid,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (prefixWidget != null) prefixWidget,
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isCopyable) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    if (context != null) {
                      Clipboard.setData(ClipboardData(text: value));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard')),
                      );
                    }
                  },
                  child: const Icon(Icons.copy, size: 14, color: _textMid),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

