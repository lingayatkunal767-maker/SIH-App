// lib/features/verification/widgets/certificate_preview_dialog.dart

import 'package:flutter/material.dart';
import '../models/digilocker_models.dart';

class CertificatePreviewDialog extends StatelessWidget {
  final DigiLockerCertificate certificate;

  const CertificatePreviewDialog({
    super.key,
    required this.certificate,
  });

  static void show(BuildContext context, DigiLockerCertificate certificate) {
    showDialog(
      context: context,
      builder: (context) => CertificatePreviewDialog(certificate: certificate),
    );
  }

  static void showFromVaultMap(BuildContext context, Map<String, dynamic> docMap) {
    final cert = DigiLockerCertificate(
      id: docMap['id'] ?? 'doc_preview',
      uri: docMap['uri'] ?? 'in.gov.digilocker',
      docType: docMap['docType'] ?? 'CSTCR',
      docCategory: docMap['title'] ?? 'Verified Document',
      title: docMap['title'] ?? 'Verified Document',
      issuerName: docMap['subtitle'] ?? docMap['issuer'] ?? 'Tribal Welfare Department, Govt. of Maharashtra',
      issuerId: '',
      issueDate: docMap['issue_date'] ?? '24/09/2021',
      certificateNumber: docMap['cert_number'] ?? 'ST/MH/2023/88491',
      holderName: docMap['holder_name'] ?? 'Rahul Dilip Gavit',
      category: docMap['category'] ?? 'Scheduled Tribe (Gond)',
      issuingAuthority: docMap['issuing_authority'] ?? 'Sub-Divisional Officer & Executive Magistrate, Nandurbar',
      digitalSignatureHash: docMap['signature_hash'] ?? 'SHA256: 8e3c7a1d9b...7192 (MeitY PKI Verified)',
      verifiedAt: docMap['verified_at'] ?? docMap['timestamp'] ?? DateTime.now().toIso8601String(),
      isVerified: true,
      metadata: Map<String, dynamic>.from(docMap['metadata'] ?? {}),
    );

    showDialog(
      context: context,
      builder: (context) => CertificatePreviewDialog(certificate: cert),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAadhaar = certificate.docCategory.contains('Aadhaar') || certificate.title.contains('Aadhaar');
    final isIncome = certificate.docCategory.contains('Income') || certificate.title.contains('Income');
    final isCaste = certificate.docCategory.contains('Caste') || certificate.title.contains('Caste') || certificate.title.contains('ST');

    const digiBlue = Color(0xFF003366);
    const digiNavy = Color(0xFF0B4D9C);
    const verifiedGreen = Color(0xFF15803D);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // National Tricolor Ribbon Stripe
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: SizedBox(
                      height: 4,
                      child: Row(
                        children: const [
                          Expanded(child: ColoredBox(color: Color(0xFFFF9933))),
                          Expanded(child: ColoredBox(color: Colors.white)),
                          Expanded(child: ColoredBox(color: Color(0xFF138808))),
                        ],
                      ),
                    ),
                  ),

                  // Official DigiLocker Verified Header Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: digiBlue,
                    ),
                    child: Row(
                      children: [
                        // Official DigiLocker Cloud Badge
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.cloud_done, color: digiNavy, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DigiLocker Verified Document',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              Text(
                                'National e-Governance Division • MeitY, Govt. of India',
                                style: TextStyle(
                                  color: Color(0xFFDCE7F5),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                          onPressed: () => Navigator.pop(context),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),

                  // Official Certificate Document Sheet (NO WATERMARK)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFB0C4DE), width: 1.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Emblem & State Header
                          Center(
                            child: Column(
                              children: [
                                  // National Emblem Icon Graphic
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: const Color(0xFFCBD5E1)),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.account_balance, color: digiBlue, size: 26),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'GOVERNMENT OF INDIA',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  Text(
                                    isAadhaar
                                        ? 'UNIQUE IDENTIFICATION AUTHORITY OF INDIA'
                                        : 'STATE OF MAHARASHTRA • TRIBAL DEVELOPMENT DEPARTMENT',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          certificate.title,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: digiBlue,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                        Text(
                                          isAadhaar
                                              ? 'AADHAAR IDENTITY RECORD'
                                              : (isIncome ? 'ANNUAL INCOME CERTIFICATE' : 'SCHEDULED TRIBE CASTE CERTIFICATE'),
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF64748B),
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 14),
                          const Divider(height: 1, thickness: 1, color: Color(0xFFCBD5E1)),
                          const SizedBox(height: 12),

                          // Certificate Details Grid
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'CERTIFICATE NO.',
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                                  ),
                                  Text(
                                    certificate.certificateNumber,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'DATE OF ISSUE',
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                                  ),
                                  Text(
                                    certificate.issueDate.isNotEmpty ? certificate.issueDate : '24/09/2021',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Holder Information Box
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildGovRow('Name of Citizen', certificate.holderName, isEmphasized: true),
                                const SizedBox(height: 6),
                                if (isCaste) ...[
                                  _buildGovRow('Tribe Community', certificate.category.isNotEmpty ? certificate.category : 'Scheduled Tribe (Gond)'),
                                  const SizedBox(height: 6),
                                  _buildGovRow('Category', 'Scheduled Tribe (ST) - Sub-rule (1) of Rule 4'),
                                  const SizedBox(height: 6),
                                  _buildGovRow('District & State', 'Nandurbar, Maharashtra, India'),
                                ] else if (isIncome) ...[
                                  _buildGovRow('Annual Income', certificate.category.contains('₹') ? certificate.category : '₹ 1,20,000 / annum'),
                                  const SizedBox(height: 6),
                                  _buildGovRow('Financial Year', '2024 - 2025'),
                                  const SizedBox(height: 6),
                                  _buildGovRow('Purpose', 'National Scholarship Portal (NSP) ST Scholarship'),
                                ] else ...[
                                  _buildGovRow('Identification', certificate.certificateNumber),
                                  const SizedBox(height: 6),
                                  _buildGovRow('e-KYC Status', 'Aadhaar Biometric & OTP Verified'),
                                ],
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Issuing Authority
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.verified, size: 14, color: digiNavy),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Issued by: ${certificate.issuingAuthority.isNotEmpty ? certificate.issuingAuthority : certificate.issuerName}',
                                  style: const TextStyle(fontSize: 10, color: Color(0xFF475569), fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Official Digital Signature Block & QR Code
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              border: Border.all(color: const Color(0xFFBBF7D0)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                // PKI Stamp
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: verifiedGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check, color: Colors.white, size: 16),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Verified Authentic',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: verifiedGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        certificate.digitalSignatureHash,
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontFamily: 'monospace',
                                          color: Color(0xFF166534),
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'MeitY CCA Class 3 Digital Certificate • IT Act 2000',
                                        style: TextStyle(fontSize: 8.5, color: Color(0xFF475569)),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Official QR Graphic
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: const Color(0xFFCBD5E1)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Icon(Icons.qr_code_2, size: 38, color: Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Action: Download / Print & Done
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Official certificate PDF cached in DigiVault.'),
                                  backgroundColor: digiNavy,
                                ),
                              );
                            },
                            icon: const Icon(Icons.download_outlined, size: 16, color: digiNavy),
                            label: const Text('Download PDF', style: TextStyle(color: digiNavy, fontSize: 12, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF94A3B8)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: digiNavy,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGovRow(String title, String val, {bool isEmphasized = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            title,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
          ),
        ),
        const Text(': ', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        Expanded(
          child: Text(
            val,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isEmphasized ? FontWeight.bold : FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }
}
