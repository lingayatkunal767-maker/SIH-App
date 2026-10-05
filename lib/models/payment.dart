// lib/models/payment.dart
// Represents a scholarship DBT disbursement record from the 'disbursements' table.

class DisbursementModel {
  final String id;
  final String applicationId;
  final double amount;
  final String status; // 'Success' | 'Processing' | 'Failed'
  final String? utrNumber;
  final String bankName;
  final String accountMasked;
  final String? failureReason;
  final DateTime? settledAt;

  const DisbursementModel({
    required this.id,
    required this.applicationId,
    required this.amount,
    required this.status,
    this.utrNumber,
    required this.bankName,
    required this.accountMasked,
    this.failureReason,
    this.settledAt,
  });

  factory DisbursementModel.fromJson(Map<String, dynamic> json) {
    return DisbursementModel(
      id: json['id'] as String? ?? '',
      applicationId: json['application_id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'Processing',
      utrNumber: json['utr_number'] as String?,
      bankName: json['bank_name'] as String? ?? 'Bank of India',
      accountMasked: json['account_masked'] as String? ?? '•••• 0000',
      failureReason: json['failure_reason'] as String?,
      settledAt: json['settled_at'] != null
          ? DateTime.tryParse(json['settled_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'application_id': applicationId,
      'amount': amount,
      'status': status,
      if (utrNumber != null) 'utr_number': utrNumber,
      'bank_name': bankName,
      'account_masked': accountMasked,
      if (failureReason != null) 'failure_reason': failureReason,
      if (settledAt != null) 'settled_at': settledAt!.toIso8601String(),
    };
  }

  String get formattedAmount => '₹${amount.toInt().toString()}';
}
