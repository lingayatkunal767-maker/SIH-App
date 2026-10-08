import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';

class ReceiptScreen extends StatelessWidget {
  final StudentModel? student;
  final ApplicationModel? application;
  final double? amount;
  final String? collegeName;
  final String? paymentMethod;
  final String? transactionId;
  final String? paymentDate;

  const ReceiptScreen({
    super.key,
    this.student,
    this.application,
    this.amount,
    this.collegeName,
    this.paymentMethod,
    this.transactionId,
    this.paymentDate,
  });

  static const Color _brown = Color(0xFF4B2127);
  static const Color _bgColor = Color(0xFFFFF5F6);
  static const Color _cardBg = Colors.white;
  static const Color _borderColor = Color(0xFFE5D5D8);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF757575);
  static const Color _green = Color(0xFF10B981);
  static const Color _lightGreen = Color(0xFFD1FAE5);
  static const Color _lightBrownBg = Color(0xFFE5D5D8);

  @override
  Widget build(BuildContext context) {
    final studentName = student?.fullName ?? 'Rahul Gavit';
    final double amountValue = amount ?? (application?.sanctionedAmount ?? 20000);
    final String amountStr = '₹${amountValue.toInt()}';
    final resolvedCollegeName = collegeName ?? application?.collegeInstitute ?? 'Govt. Tribal College, Nandurbar';
    final academicYear = application?.academicYear ?? 'AY 2024–25';
    final schemeName = application?.schemeName ?? 'Pre-Matric Scholarship';
    final txnId = transactionId ?? 'TXN240929001';
    final payMethod = paymentMethod ?? 'UPI (rahulgavit@okhdfcbank)';
    final dateStr = paymentDate ?? '29 Sep 2026, 10:30 AM';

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
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: _textDark, size: 24),
                    ),
                    const Text(
                      'Payment Receipt',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_outlined, color: _brown, size: 22),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(
                          text: 'Scholarship Fee Receipt\nAmount: $amountStr\nCollege: $resolvedCollegeName\nStudent: $studentName\nTXN ID: $txnId',
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Receipt details copied for sharing')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Receipt Container
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Top Green Banner area
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        decoration: const BoxDecoration(
                          color: _lightGreen,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: _green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check, color: Colors.white, size: 24),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Payment Successful',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _green,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              amountStr,
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: _textDark,
                                fontFamily: 'serif',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 13,
                                color: _textMid,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Zig-zag divider effect using a container and dashed line approach
                      Stack(
                        children: [
                          Container(
                            height: 1,
                            color: Colors.transparent,
                          ),
                          Positioned(
                            left: -10,
                            top: -10,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: _bgColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -10,
                            top: -10,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: _bgColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: _borderColor,
                                style: BorderStyle.solid,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildReceiptRow('Paid to', resolvedCollegeName),
                              const SizedBox(height: 16),
                              _buildReceiptRow('Purpose', 'College Fee Payment'),
                              const SizedBox(height: 16),
                              _buildReceiptRow('Academic Year', academicYear),
                              const SizedBox(height: 16),
                              _buildReceiptRow('Scheme', schemeName),
                              
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Divider(color: _borderColor),
                              ),
                              
                              _buildReceiptRow('Paid by', studentName),
                              const SizedBox(height: 16),
                              _buildReceiptRow('Payment Method', payMethod),
                              const SizedBox(height: 16),
                              
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Transaction ID',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _textMid,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        txnId,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: _textDark,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(text: txnId));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Copied to clipboard')),
                                          );
                                        },
                                        child: const Icon(Icons.copy, size: 14, color: _textMid),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Bottom bar of receipt
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: const BoxDecoration(
                          color: _lightBrownBg,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_user_outlined, color: _brown, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'National Scholarship Portal Verified',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _brown,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Download Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Receipt $txnId downloaded successfully'),
                          backgroundColor: const Color(0xFF2E7D32),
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
                        Icon(Icons.file_download_outlined, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Download PDF',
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
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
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
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
