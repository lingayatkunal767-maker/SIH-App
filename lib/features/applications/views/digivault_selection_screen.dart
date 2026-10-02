import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';

class DigivaultSelectionScreen extends StatelessWidget {
  final String documentTitle;

  const DigivaultSelectionScreen({super.key, required this.documentTitle});

  @override
  Widget build(BuildContext context) {
    final themeBg = const Color(0xFFFFF5F6);
    final primaryBrown = const Color(0xFF7A3E48);

    return Scaffold(
      backgroundColor: themeBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Color(0xFF36151C)),
        ),
        title: const Text(
          'DigiVault - Select Document',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF36151C),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select a document to link for "$documentTitle"',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF7A5C61),
              ),
            ),
            const SizedBox(height: 16),
            _buildDocumentItem(
              context, 
              title: documentTitle,
              subtitle: 'Saved 2 days ago • Verified',
              primaryBrown: primaryBrown,
            ),
            const SizedBox(height: 12),
            _buildDocumentItem(
              context, 
              title: '$documentTitle (Old)',
              subtitle: 'Saved 1 year ago • Verified',
              primaryBrown: primaryBrown,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentItem(BuildContext context, {required String title, required String subtitle, required Color primaryBrown}) {
    return GestureDetector(
      onTap: () {
        // Return true indicating a document was successfully selected
        Navigator.pop(context, true);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF3E8DF)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF7F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.insert_drive_file, color: primaryBrown, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF36151C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7A5C61),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
