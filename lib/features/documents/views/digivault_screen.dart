import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/documents/views/add_document_screen.dart';
import 'package:sih_app/features/verification/models/digilocker_models.dart';
import 'package:sih_app/features/verification/services/digilocker_service.dart';
import 'package:sih_app/features/verification/widgets/certificate_preview_dialog.dart';
import 'package:sih_app/features/verification/widgets/digilocker_auth_sheet.dart';

class DigivaultScreen extends StatefulWidget {
  const DigivaultScreen({super.key});

  @override
  State<DigivaultScreen> createState() => _DigivaultScreenState();
}

class _DigivaultScreenState extends State<DigivaultScreen> {
  String _getLocalizedTitle(String rawTitle, AppLocalizations? l10n) {
    final lower = rawTitle.toLowerCase();
    if (lower.contains('income')) return l10n?.incomeCertificateTitle ?? rawTitle;
    if (lower.contains('caste') || lower.contains('st') || lower.contains('tribe')) return l10n?.stCertificateTitle ?? rawTitle;
    if (lower.contains('bonafide')) return l10n?.docBonafide ?? rawTitle;
    if (lower.contains('domicile')) return l10n?.docDomicileAndNationality ?? rawTitle;
    if (lower.contains('aadhaar') || lower.contains('aadhar')) return l10n?.docAadhar ?? rawTitle;
    if (lower.contains('marksheet')) return l10n?.recentMarksheet ?? rawTitle;
    if (lower.contains('ration')) return l10n?.docRationCard ?? rawTitle;
    if (lower.contains('declaration')) return l10n?.docDeclaration ?? rawTitle;
    return rawTitle;
  }

  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _borderColor = Color(0xFFEDE0D6);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textMid = Color(0xFF555555);
  static const Color _textLight = Color(0xFF9E9E9E);

  List<Map<String, dynamic>> _documents = [];
  String _studentName = 'Rahul Gavit';
  String _studentInitials = 'RG';

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final String? docsJson = prefs.getString('digivault_documents');
    final String? name = prefs.getString('student_name');

    if (name != null && name.isNotEmpty) {
      _studentName = name;
      final parts = name.trim().split(' ');
      if (parts.length >= 2) {
        _studentInitials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        _studentInitials = name.substring(0, 1).toUpperCase();
      }
    }
    
    if (docsJson != null) {
      final List<dynamic> decoded = jsonDecode(docsJson);
      final List<Map<String, dynamic>> loaded = [];
      for (final item in decoded) {
        final doc = Map<String, dynamic>.from(item as Map);
        var title = (doc['title'] ?? '').toString();
        var subtitle = (doc['subtitle'] ?? '').toString();

        // Normalize titles to clean standard government terms
        if (title.contains('Caste') || title.contains('ST') || title.contains('Tribe')) {
          title = 'ST Caste Certificate';
          if (subtitle.isEmpty || subtitle == 'Tribe Attestation' || subtitle.contains('Revenue')) {
            subtitle = 'Tribal Development Dept, Govt. of Maharashtra';
          }
        } else if (title.contains('Income')) {
          title = 'Income Certificate';
          if (subtitle.isEmpty || subtitle == 'Revenue Authority') {
            subtitle = 'Revenue & Land Records Dept';
          }
        } else if (title.contains('Aadhaar')) {
          title = 'Aadhaar Card';
          if (subtitle.isEmpty || subtitle == 'DigiLocker National Gateway') {
            subtitle = 'Unique Identification Authority of India (UIDAI)';
          }
        } else if (title.contains('Marksheet')) {
          title = 'Recent Marksheet';
          if (subtitle.isEmpty) {
            subtitle = 'Academic Record (HSC / Board)';
          }
        }

        doc['title'] = title;
        doc['subtitle'] = subtitle;
        loaded.add(doc);
      }
      setState(() {
        _documents = loaded;
      });
    } else {
      // Load initial verified documents if vault is empty on first load
      setState(() {
        _documents = [
          {
            'title': 'Aadhaar Card',
            'subtitle': 'Unique Identification Authority of India (UIDAI)',
            'status': 'Verified',
            'cert_number': 'XXXX-XXXX-4589',
            'holder_name': 'Rahul Dilip Gavit',
          },
          {
            'title': 'ST Caste Certificate',
            'subtitle': 'Tribal Development Dept, Govt. of Maharashtra',
            'status': 'Verified',
            'cert_number': 'ST/MH/2023/88491',
            'holder_name': 'Rahul Dilip Gavit',
            'category': 'Scheduled Tribe (Gond)',
          },
          {
            'title': 'Income Certificate',
            'subtitle': 'Revenue & Land Records Dept',
            'status': 'Verified',
            'cert_number': 'INC/MH/2024/11942',
            'holder_name': 'Rahul Dilip Gavit',
            'category': '₹ 1,20,000 / annum',
          },
        ];
      });
      _saveDocuments();
    }
  }

  Future<void> _saveDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('digivault_documents', jsonEncode(_documents));
  }

  void _deleteDocument(int index) {
    setState(() {
      _documents.removeAt(index);
    });
    _saveDocuments();
  }

  IconData _resolveDocIcon(Map<String, dynamic> doc) {
    final title = (doc['title'] ?? '').toString().toLowerCase();
    final subtitle = (doc['subtitle'] ?? '').toString().toLowerCase();
    final type = (doc['type'] ?? doc['docType'] ?? '').toString().toLowerCase();

    if (title.contains('aadhaar') || subtitle.contains('uidai') || type.contains('adhar')) {
      return Icons.fingerprint;
    }
    if (title.contains('caste') || title.contains('st') || title.contains('tribe') || type.contains('cstcr')) {
      return Icons.account_balance;
    }
    if (title.contains('income') || subtitle.contains('revenue') || type.contains('incer')) {
      return Icons.currency_rupee;
    }
    if (title.contains('marksheet') || title.contains('hsc') || title.contains('academic')) {
      return Icons.school_outlined;
    }
    if (title.contains('bonafide')) {
      return Icons.verified_user_outlined;
    }
    if (title.contains('domicile')) {
      return Icons.home_work_outlined;
    }
    if (title.contains('ration')) {
      return Icons.food_bank_outlined;
    }
    return Icons.description_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(l10n),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        const Icon(Icons.create_new_folder_outlined, size: 16, color: _brown),
                        const SizedBox(width: 8),
                        Text(
                          l10n?.documentRepository ?? 'DOCUMENT REPOSITORY',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: _textMid,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n?.navDigiVault ?? 'DigiVault',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: _textDark,
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n?.manageReuseDocumentsDesc ?? 'Manage and reuse verified scholarship documents.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _textMid,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // My Documents Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text(
                              l10n?.myDocumentsTitle ?? 'My Documents',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _softPeach,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${_documents.length}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: _brown,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: _handleSyncDigiLocker,
                          icon: const Icon(Icons.sync, size: 16, color: _brown),
                          label: Text(
                            l10n?.syncDigiLockerBtn ?? 'Sync DigiLocker',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _brown,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Document Cards List
                    _documents.isEmpty
                        ? Container(
                            padding: const EdgeInsets.all(24.0),
                            decoration: BoxDecoration(
                              color: _cardBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text('No documents in your vault', style: TextStyle(color: _textLight)),
                            ),
                          )
                        : Column(
                            children: _documents.asMap().entries.map((entry) {
                              return _buildDocCard(index: entry.key, doc: entry.value);
                            }).toList(),
                          ),
                    const SizedBox(height: 24),

                    // Add Document Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddDocumentScreen(),
                            ),
                          );
                          if (result == true) {
                            _loadDocuments(); // Reload if a document was added
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brown,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(
                          l10n?.addDocumentBtn ?? 'Add Document',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Info Box
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _softPeach,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.verified_outlined, color: _brown, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n?.vaultSecureStorageInfo ?? 'Verified documents stored securely in your National Scholarship DigiVault.',
                              style: TextStyle(
                                fontSize: 12,
                                color: _textMid,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(AppLocalizations? l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: const BoxDecoration(
        color: _bgColor,
        border: Border(bottom: BorderSide(color: _borderColor, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.navDigiVault ?? 'Digivault',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n?.mota ?? 'MINISTRY OF TRIBAL AFFAIRS',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: _textMid,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Avatar placeholder
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: _softPeach,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.network(
                'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_studentName)}&background=5D3F2E&color=fff',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Text(
                    _studentInitials,
                    style: const TextStyle(
                      color: _brown,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocCard({
    required int index,
    required Map<String, dynamic> doc,
  }) {
    final l10n = AppLocalizations.of(context);
    final title = _getLocalizedTitle((doc['title'] ?? 'Document').toString(), AppLocalizations.of(context));
    final subtitle = (doc['subtitle'] ?? 'Issued Government Document').toString();
    final status = (doc['status'] ?? 'Verified').toString();
    final isVerified = status == 'Verified' || doc['is_verified'] == true;
    final certNumber = (doc['cert_number'] ?? doc['certificateNumber'] ?? '').toString();
    final iconData = _resolveDocIcon(doc);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            CertificatePreviewDialog.showFromVaultMap(context, doc);
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Official Document Icon Box
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _softPeach,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Icon(iconData, color: _brown, size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title & Subtitle (Has generous horizontal room)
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
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _textMid,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Actions: Preview & Delete
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_red_eye_outlined, color: _brown, size: 20),
                          tooltip: 'Preview Certificate',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: () {
                            CertificatePreviewDialog.showFromVaultMap(context, doc);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 20),
                          tooltip: 'Delete',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: () => _confirmDelete(index, title),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),
                // Footer Row: Verified Badge + Certificate Number
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isVerified ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isVerified ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isVerified ? Icons.check_circle : Icons.info_outline,
                            size: 12,
                            color: isVerified ? const Color(0xFF15803D) : _textMid,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isVerified ? l10n?.digilockerVerifiedBadge ?? 'DigiLocker Verified' : 'Available',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: isVerified ? const Color(0xFF15803D) : _textMid,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (certNumber.isNotEmpty)
                      Flexible(
                        child: Text(
                          certNumber,
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(int index, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text('Are you sure you want to delete $title from your DigiVault?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: _textMid)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteDocument(index);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSyncDigiLocker() async {
    final validation = await DigiLockerService().validateAllVaultDocuments();
    if (!mounted) return;

    final allFetched = (validation['Aadhaar Identity']?.isAlreadyFetched ?? false) &&
        (validation['ST Caste Certificate']?.isAlreadyFetched ?? false) &&
        (validation['Income Certificate']?.isAlreadyFetched ?? false);

    if (allFetched) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.verified, color: Color(0xFF15803D), size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DigiVault Fully Synchronized',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'All primary scholarship certificates are verified & up to date.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 12),

              _buildSyncStatusRow('Aadhaar Card', validation['Aadhaar Identity']),
              _buildSyncStatusRow('ST Caste Certificate', validation['ST Caste Certificate']),
              _buildSyncStatusRow('Income Certificate', validation['Income Certificate']),

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        DigiLockerAuthSheet.show(
                          context,
                          onVerificationComplete: (_) => _loadDocuments(),
                        );
                      },
                      icon: const Icon(Icons.sync, size: 16, color: Color(0xFF003366)),
                      label: const Text('Re-authenticate', style: TextStyle(color: Color(0xFF003366), fontWeight: FontWeight.bold, fontSize: 12.5)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    } else {
      DigiLockerAuthSheet.show(
        context,
        onVerificationComplete: (_) {
          _loadDocuments();
        },
      );
    }
  }

  Widget _buildSyncStatusRow(String name, DigiLockerValidationResult? res) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 15, color: Color(0xFF15803D)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
            ),
          ),
          Text(
            res?.certificateNumber ?? 'Verified',
            style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
