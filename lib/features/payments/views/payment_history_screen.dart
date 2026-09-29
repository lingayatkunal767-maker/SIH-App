import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/features/payments/views/payment_details_screen.dart';
import 'package:sih_app/features/payments/views/receipt_screen.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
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
                        image: const DecorationImage(
                          image: NetworkImage('https://ui-avatars.com/api/?name=Rahul+Gavit&background=random'),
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

                // AY 2024-25 Timeline
                _buildTimelineHeader('AY 2024–25'),
                const SizedBox(height: 16),
                
                // Card 1: DBT DIRECT BENEFIT TRANSFER
                _buildHistoryCard(
                  header: 'DBT DIRECT BENEFIT TRANSFER',
                  status: 'Received',
                  title: 'Pre-Matric Scholarship',
                  amountLabel: 'SCHOLARSHIP AMOUNT',
                  amount: '₹48,000',
                  amountIcon: Icons.account_balance_wallet_outlined,
                  details: [
                    _DetailRow('DBT Status', 'Received'),
                    _DetailRow('Received on', '24 Sep 2026'),
                    _DetailRow('Bank Account', '•••• 1234'),
                  ],
                  actionLabel: 'View Payment Details',
                  actionOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PaymentDetailsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Card 2: COLLEGE FEE PAYMENT
                _buildHistoryCard(
                  header: 'COLLEGE FEE PAYMENT',
                  status: 'Paid',
                  title: 'Govt. Tribal College, Nandurbar',
                  amountLabel: 'AMOUNT PAID',
                  amount: '₹48,000',
                  amountIcon: Icons.description_outlined,
                  details: [
                    _DetailRow('Payment Status', 'Paid'),
                    _DetailRow('Paid on', '29 Sep 2026'),
                    _DetailRow('Transaction ID', 'TXN240929001', isCopyable: true, context: context),
                  ],
                  actionLabel: 'View Receipt',
                  actionOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ReceiptScreen()),
                    );
                  },
                ),
                const SizedBox(height: 32),

                // AY 2023-24 Timeline
                _buildTimelineHeader('AY 2023–24'),
                const SizedBox(height: 16),
                
                // Card 3: DBT DIRECT BENEFIT TRANSFER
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
                    _DetailRow('Bank Account', '•••• 1234'),
                  ],
                  actionLabel: 'View Payment Details',
                  actionOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PaymentDetailsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Card 4: COLLEGE DISBURSEMENT
                _buildHistoryCard(
                  header: 'COLLEGE DISBURSEMENT',
                  status: 'Paid',
                  title: 'College Fee Payment',
                  amountLabel: 'AMOUNT PAID',
                  amount: '₹35,000',
                  amountIcon: Icons.description_outlined,
                  details: [
                    _DetailRow('Payment Status', 'Paid'),
                  ],
                  actionLabel: 'View Receipt',
                  actionOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ReceiptScreen()),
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
