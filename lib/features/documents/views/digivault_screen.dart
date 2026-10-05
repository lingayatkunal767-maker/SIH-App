import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/documents/views/document_provisioning_screen.dart';

class DigivaultScreen extends StatefulWidget {
  const DigivaultScreen({super.key});

  @override
  State<DigivaultScreen> createState() => _DigivaultScreenState();
}

class _DigivaultScreenState extends State<DigivaultScreen> {
  static const Color _primaryRed = Color(0xFF5D2A33);
  static const Color _bgColor = Color(0xFFFFF5F6);
  static const Color _cardBg = Colors.white;
  static const Color _softPink = Color(0xFFFBE9EB);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textMid = Color(0xFF555555);

  List<Map<String, dynamic>> _documents = [];

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final String? docsJson = prefs.getString('digivault_documents');
    
    if (docsJson != null) {
      final List<dynamic> decoded = jsonDecode(docsJson);
      setState(() {
        _documents = decoded.cast<Map<String, dynamic>>();
      });
    } else {
      // Load initial dummy documents if vault is empty on first load
      setState(() {
        _documents = [
          {
            'title': 'ST Certificate',
            'subtitle': 'Tribe Attestation',
            'status': 'Verified',
            'icon': Icons.badge_outlined.codePoint,
          },
          {
            'title': 'Income Certificate',
            'subtitle': 'Revenue Authority',
            'status': 'Verified',
            'icon': Icons.account_balance_outlined.codePoint,
          },
          {
            'title': 'Recent Marksheet',
            'subtitle': 'Academic Record',
            'status': 'Available',
            'icon': Icons.school_outlined.codePoint,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    const Icon(Icons.create_new_folder_outlined, size: 16, color: _primaryRed),
                    const SizedBox(width: 8),
                    const Text(
                      'DOCUMENT REPOSITORY',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: _primaryRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n?.navDigiVault ?? 'DigiVault',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _primaryRed,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage and reuse verified scholarship documents.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 32),

                // My Documents Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'My Documents',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    Text(
                      '${_documents.length} Records',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // List Container
                Container(
                  decoration: BoxDecoration(
                    color: _cardBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _documents.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Center(
                            child: Text('No documents in your vault', style: TextStyle(color: Colors.grey.shade600)),
                          ),
                        )
                      : Column(
                          children: _documents.asMap().entries.map((entry) {
                            final int index = entry.key;
                            final doc = entry.value;
                            return Column(
                              children: [
                                _buildDocItem(
                                  index: index,
                                  icon: IconData(doc['icon'] ?? Icons.insert_drive_file_outlined.codePoint, fontFamily: 'MaterialIcons'),
                                  iconBg: _softPink,
                                  title: doc['title'],
                                  subtitle: doc['subtitle'],
                                  badgeText: doc['status'],
                                  badgeIcon: doc['status'] == 'Verified' ? Icons.check : Icons.access_time,
                                ),
                                if (index < _documents.length - 1)
                                  Divider(height: 1, color: Colors.grey.shade200, indent: 0, endIndent: 0),
                              ],
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 24),

                // Add Document Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DocumentProvisioningScreen(),
                        ),
                      );
                      if (result == true) {
                        _loadDocuments(); // Reload if a document was added
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text(
                      'Add Document',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Info Box
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _softPink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(Icons.verified_user_outlined, color: _primaryRed, size: 18),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Verified documents stored securely in your National Scholarship DigiVault.',
                          style: TextStyle(
                            fontSize: 13,
                            color: _textDark,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }

  Widget _buildDocItem({
    required int index,
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
    required String badgeText,
    required IconData badgeIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _primaryRed, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _softPink,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (badgeText == 'Verified')
                  const Icon(
                    Icons.check,
                    size: 14,
                    color: _primaryRed,
                  ),
                if (badgeText == 'Verified') const SizedBox(width: 4),
                Text(
                  badgeText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _primaryRed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.grey.shade600, size: 20),
            onSelected: (value) {
              if (value == 'view') {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Viewing document...')),
                );
              } else if (value == 'delete') {
                _deleteDocument(index);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'view',
                child: Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('View Document'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete Document', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
