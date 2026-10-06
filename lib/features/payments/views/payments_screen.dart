import 'package:flutter/material.dart';
import 'package:sih_app/features/payments/views/dbt_status_screen.dart';
import 'package:sih_app/features/payments/views/pay_to_college_screen.dart';
import 'package:sih_app/features/payments/views/payment_history_screen.dart';
import 'package:sih_app/features/applications/views/application_details_screen.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/student.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/payment.dart';

class PaymentsScreen extends StatefulWidget {
  final Function(int) onNavigate;

  const PaymentsScreen({super.key, required this.onNavigate});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {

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

  @override
  void initState() {
    super.initState();
    _loadPaymentData();
  }

  Future<void> _loadPaymentData() async {
    try {
      final s = await SupabaseService.fetchStudent();
      final apps = await SupabaseService.fetchApplications(studentId: s?.id);
      final appId = apps.isNotEmpty ? apps.first.id : null;
      final disb = await SupabaseService.fetchDisbursements(appId);
      if (mounted) {
        setState(() {
          _student = s;
          if (apps.isNotEmpty) _application = apps.first;
          _disbursements = disb;
        });
      }
    } catch (e) {
      debugPrint('Payments data error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentName = _student?.fullName ?? 'Student';
    final appStatus = _application?.status ?? 'Active';
    final isDisbursed = appStatus.toLowerCase() == 'disbursed' || _disbursements.isNotEmpty;
    final isSanctioned = appStatus.toLowerCase() == 'sanctioned';

    Color appBadgeBg = _greenBg;
    Color appBadgeText = _greenText;
    if (isDisbursed) {
      appBadgeBg = const Color(0xFFE8F5E9);
      appBadgeText = const Color(0xFF2E7D32);
    } else if (isSanctioned) {
      appBadgeBg = const Color(0xFFFFF3E0);
      appBadgeText = const Color(0xFFE65100);
    } else {
      appBadgeBg = const Color(0xFFEFE8E2);
      appBadgeText = _brown;
    }

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: _brown,
          onRefresh: _loadPaymentData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back to Home
                  GestureDetector(
                    onTap: () => widget.onNavigate(0),
                  child: const Row(
                    children: [
                      Icon(Icons.arrow_back, color: _brown, size: 18),
                      SizedBox(width: 4),
                      Text(
                        'Back to Home',
                        style: TextStyle(
                          color: _brown,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Header & Avatar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MINISTRY OF TRIBAL AFFAIRS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: _textMid,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Payments',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: _textDark,
                            fontFamily: 'serif',
                          ),
                        ),
                      ],
                    ),
                    Stack(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _borderColor, width: 2),
                            image: DecorationImage(
                              image: NetworkImage('https://ui-avatars.com/api/?name=${Uri.encodeComponent(studentName)}&background=random'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _greenText,
                              shape: BoxShape.circle,
                              border: Border.all(color: _cardBg, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Active Application Card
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _softPeach,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.school_outlined, color: _brown, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'SCHOLARSHIP APPLICATION',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: _textMid,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _application?.courseName ?? 'Post-Matric Scholarship for ST Students',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: _textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _application?.academicYear ?? 'Academic Year 2024–25',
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
                              color: appBadgeBg,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: appBadgeText,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  appStatus.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: appBadgeText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: _borderColor),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'APPLICATION ID',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: _textMid,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _application?.id ?? 'MOTA-2024-08172',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () {
                              if (_application != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ApplicationDetailsScreen(applicationId: _application!.id),
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _softPeach,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                children: [
                                  Text(
                                    'View Details',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _brown,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(Icons.arrow_forward, size: 14, color: _brown),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Payment Options Title
                const Text(
                  'Payment Options',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Manage your scholarship payments and check status.',
                  style: TextStyle(
                    fontSize: 13,
                    color: _textMid,
                  ),
                ),
                const SizedBox(height: 16),

                // Options List
                _buildOptionTile(
                  icon: Icons.account_balance_outlined,
                  title: 'DBT Status',
                  subtitle: isDisbursed
                      ? 'Scholarship of ₹${(_disbursements.isNotEmpty ? _disbursements.first.amount : (_application?.sanctionedAmount ?? 20000)).toInt()} credited to ${_application?.bankName ?? "Bank"}'
                      : (_application?.accountNumberMasked != null
                          ? 'Linked to ${_application!.bankName ?? "Bank"} (${_application!.accountNumberMasked})'
                          : 'Check your Direct Benefit Transfer status'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DbtStatusScreen(
                          student: _student,
                          application: _application,
                          disbursements: _disbursements,
                        ),
                      ),
                    );
                  },
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDisbursed ? const Color(0xFFE8F5E9) : (isSanctioned ? const Color(0xFFFFF3E0) : _greenBg),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 12, color: isDisbursed ? const Color(0xFF2E7D32) : (isSanctioned ? const Color(0xFFE65100) : _greenText)),
                        const SizedBox(width: 4),
                        Text(
                          isDisbursed ? 'Credited' : (isSanctioned ? 'Sanctioned' : 'Linked'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isDisbursed ? const Color(0xFF2E7D32) : (isSanctioned ? const Color(0xFFE65100) : _greenText),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                _buildOptionTile(
                  icon: Icons.currency_rupee_outlined,
                  title: 'Pay the Scholarship',
                  subtitle: isDisbursed
                      ? 'Scholarship amount ₹${(_disbursements.isNotEmpty ? _disbursements.first.amount : (_application?.sanctionedAmount ?? 20000)).toInt()} received. Pay directly to college'
                      : 'Once scholarship is disbursed via DBT, pay directly to your college',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PayToCollegeScreen(
                          student: _student,
                          application: _application,
                          disbursements: _disbursements,
                        ),
                      ),
                    );
                  },
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDisbursed ? const Color(0xFFE8F5E9) : _orangeBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      isDisbursed ? 'READY TO PAY' : 'PENDING',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isDisbursed ? const Color(0xFF2E7D32) : _orangeText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                _buildOptionTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'Payment History',
                  subtitle: _disbursements.isNotEmpty
                      ? '${_disbursements.length} disbursement record(s) and receipts'
                      : 'View your past scholarship payments, receipts',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentHistoryScreen(
                          student: _student,
                          application: _application,
                          disbursements: _disbursements,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Need Help Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: _softPeach,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.info_outline, color: _brown, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Need Help?',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'If you face any issue with payments, contact your District Nodal Officer or visit the Help & Support section.',
                              style: TextStyle(
                                fontSize: 13,
                                color: _textMid,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Row(
                              children: [
                                Text(
                                  'Contact Support',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: _brown,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward, size: 16, color: _brown),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Footer Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _softPeach,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: _brown, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'DIRECT BENEFIT TRANSFER SECURED UNDER NATIONAL SCHOLARSHIP QUOTA PORTAL',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _brown,
                            letterSpacing: 0.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () {},
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _softPeach,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: _brown, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: _textMid,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing,
                  const SizedBox(width: 8),
                ] else ...[
                  const SizedBox(width: 16),
                ],
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Icon(Icons.chevron_right, color: _textMid, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
