import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/documents/views/add_document_screen.dart';

class DigivaultScreen extends StatefulWidget {
  const DigivaultScreen({super.key});

  @override
  State<DigivaultScreen> createState() => _DigivaultScreenState();
}

class _DigivaultScreenState extends State<DigivaultScreen> {
  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _borderColor = Color(0xFFEDE0D6);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textMid = Color(0xFF555555);
  static const Color _textLight = Color(0xFF9E9E9E);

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
                        const Text(
                          'DOCUMENT REPOSITORY',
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
                    const Text(
                      'Manage and reuse verified scholarship documents.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _textMid,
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
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                        Text(
                          '${_documents.length} Records',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _textMid,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // List Container
                    Container(
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _documents.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(24.0),
                              child: Center(
                                child: Text('No documents in your vault', style: TextStyle(color: _textLight)),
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
                                      iconBg: const Color(0xFFF1E6DF),
                                      title: doc['title'],
                                      subtitle: doc['subtitle'],
                                      badgeText: doc['status'],
                                      badgeIcon: doc['status'] == 'Verified' ? Icons.check_circle_outline : Icons.find_in_page_outlined,
                                    ),
                                    if (index < _documents.length - 1)
                                      const Divider(height: 1, color: _bgColor, indent: 70, endIndent: 20),
                                  ],
                                );
                              }).toList(),
                            ),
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
                        label: const Text(
                          'Add Document',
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
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(Icons.verified_outlined, color: _brown, size: 18),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Verified documents stored securely in your National Scholarship DigiVault.',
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
                const Text(
                  'MINISTRY OF TRIBAL AFFAIRS',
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
                'https://ui-avatars.com/api/?name=Rahul+Gavit&background=random',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Text(
                    'RG',
                    style: TextStyle(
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: _brown, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _textMid,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _softPeach,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  badgeIcon,
                  size: 12,
                  color: _brown,
                ),
                const SizedBox(width: 4),
                Text(
                  badgeText,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _brown,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Delete Button
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () {
              // Show confirmation dialog before deleting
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
            },
          ),
        ],
      ),
    );
  }
}
