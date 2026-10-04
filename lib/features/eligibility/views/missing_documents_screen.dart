import 'package:flutter/material.dart';
import 'package:sih_app/l10n/app_localizations.dart';
import 'package:sih_app/features/home/views/home_screen.dart';

class MissingDocumentsScreen extends StatefulWidget {
  const MissingDocumentsScreen({super.key});

  @override
  State<MissingDocumentsScreen> createState() => _MissingDocumentsScreenState();
}

class _MissingDocumentsScreenState extends State<MissingDocumentsScreen> {
  String _selectedSource = 'digilocker';
  bool _incomeAdded = false;
  bool _bankAdded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeBg = const Color(0xFFFDF9F9); // Very light warm background
    final maroonColor = const Color(0xFF4B2127);
    final textMid = const Color(0xFF7A5C61);
    final greenColor = const Color(0xFF4C8561);
    final missingColor = const Color(0xFFD67367); // Soft red/orange for missing
    final disabledColor = const Color(0xFFEAD9DB);
    
    final int pendingCount = (_incomeAdded ? 0 : 1) + (_bankAdded ? 0 : 1);
    final int attachedCount = 1 + (_incomeAdded ? 1 : 0) + (_bankAdded ? 1 : 0);
    final bool allAdded = pendingCount == 0;

    return Scaffold(
      backgroundColor: themeBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: maroonColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'TRIBAL AFFAIRS',
              style: TextStyle(
                color: textMid,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              l10n?.applicationsTitle ?? 'Applications',
              style: TextStyle(
                color: maroonColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: maroonColor,
              radius: 16,
              child: const Icon(Icons.person_outline, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Header
              Text(
                '${l10n?.ministryOfTribalAffairsSubtitle ?? "MINISTRY OF TRIBAL AFFAIRS"} • ${l10n?.postMatricScholarship?.toUpperCase() ?? "POST-MATRIC SCHOLARSHIP"}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: maroonColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Documents Needed',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: maroonColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide the missing documents to proceed with your application.',
                style: TextStyle(
                  fontSize: 13,
                  color: textMid,
                  height: 1.4,
                ),
              ),
              
              const SizedBox(height: 32),

              // Source Selection Section
              _buildSectionHeader('SELECT DOCUMENT SOURCE', '3 Available', textMid),
              const SizedBox(height: 12),
              _buildSourceOption('digilocker', Icons.sync, 'DigiLocker', 'Fetch official document', maroonColor, textMid),
              const SizedBox(height: 8),
              _buildSourceOption('digivault', Icons.lock_outline, 'DigiVault', 'Use saved document', maroonColor, textMid),
              const SizedBox(height: 8),
              _buildSourceOption('upload', Icons.upload_file, 'Upload', 'Upload from phone', maroonColor, textMid),

              const SizedBox(height: 32),

              // Required Documents
              _buildSectionHeader('REQUIRED DOCUMENTS', '$pendingCount Pending', textMid),
              const SizedBox(height: 12),
              if (!_incomeAdded)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildPendingDocCard(
                    Icons.payments_outlined,
                    l10n?.incomeCertificateTitle ?? 'Income Certificate',
                    missingColor,
                    maroonColor,
                    textMid,
                    () => setState(() => _incomeAdded = true),
                  ),
                ),
              if (!_bankAdded)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildPendingDocCard(
                    Icons.account_balance_outlined,
                    'Bank / DBT Document',
                    missingColor,
                    maroonColor,
                    textMid,
                    () => setState(() => _bankAdded = true),
                  ),
                ),
              if (allAdded)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Center(
                    child: Text(
                      'All required documents added.',
                      style: TextStyle(color: greenColor, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Attached Documents
              _buildSectionHeader('ATTACHED & STORED DOCUMENTS', '$attachedCount Attached', textMid),
              const SizedBox(height: 12),
              _buildAttachedDocCard(
                Icons.school_outlined,
                'Institution Certificate',
                'Fetched via DigiLocker • Ready',
                greenColor,
                maroonColor,
                textMid,
              ),
              if (_incomeAdded)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: _buildAttachedDocCard(
                    Icons.payments_outlined,
                    l10n?.incomeCertificateTitle ?? 'Income Certificate',
                    'Fetched via $_selectedSourceTitle • Ready',
                    greenColor,
                    maroonColor,
                    textMid,
                  ),
                ),
              if (_bankAdded)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: _buildAttachedDocCard(
                    Icons.account_balance_outlined,
                    'Bank / DBT Document',
                    'Fetched via $_selectedSourceTitle • Ready',
                    greenColor,
                    maroonColor,
                    textMid,
                  ),
                ),

              const SizedBox(height: 40),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: allAdded ? () {
                    // Action for continue
                  } : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: allAdded ? maroonColor : const Color(0xFFF1E6E5),
                    foregroundColor: allAdded ? Colors.white : textMid,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n?.continueApplication ?? 'Continue Application',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: allAdded ? Colors.white : textMid,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18, color: allAdded ? Colors.white : textMid),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  allAdded
                      ? 'Ready to submit your application.'
                      : 'Add $pendingCount pending documents to activate submission.',
                  style: TextStyle(
                    fontSize: 12,
                    color: textMid,
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: maroonColor,
        unselectedItemColor: textMid,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        currentIndex: 1, // Applications
        onTap: (index) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen(initialIndex: index)),
            (route) => false,
          );
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n?.navHome ?? 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.description_outlined),
            activeIcon: const Icon(Icons.description),
            label: l10n?.navApplications ?? 'Applications',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.folder_outlined),
            activeIcon: const Icon(Icons.folder),
            label: l10n?.navDigiVault ?? 'DigiVault',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.payments_outlined),
            activeIcon: const Icon(Icons.payments),
            label: l10n?.navPayments ?? 'Payments',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n?.navProfile ?? 'Profile',
          ),
        ],
      ),
    );
  }

  String get _selectedSourceTitle {
    switch (_selectedSource) {
      case 'digivault': return 'DigiVault';
      case 'upload': return 'Upload';
      default: return 'DigiLocker';
    }
  }

  Widget _buildSectionHeader(String title, String badgeText, Color textMid) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFF5A5A5A),
            letterSpacing: 0.5,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF3EAE8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: textMid,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSourceOption(String value, IconData icon, String title, String subtitle, Color maroonColor, Color textMid) {
    final bool isSelected = _selectedSource == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSource = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? maroonColor : const Color(0xFFF5EBEB),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFF3EAE8) : const Color(0xFFFCF5F4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon, 
                color: isSelected ? maroonColor : textMid.withValues(alpha: 0.6), 
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? maroonColor : maroonColor.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: textMid,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? maroonColor : const Color(0xFFEAD9DB),
                border: Border.all(
                  color: isSelected ? maroonColor : const Color(0xFFEAD9DB),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingDocCard(IconData icon, String title, Color missingColor, Color maroonColor, Color textMid, VoidCallback onAdd) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF5EBEB)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFCF5F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: maroonColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: maroonColor,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8E9E7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'MISSING',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: maroonColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 36,
            width: 64,
            child: ElevatedButton(
              onPressed: onAdd,
              style: ElevatedButton.styleFrom(
                backgroundColor: maroonColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachedDocCard(IconData icon, String title, String subtitle, Color greenColor, Color maroonColor, Color textMid) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF5EBEB)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFCF5F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: maroonColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: maroonColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: textMid,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2ED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 12, color: greenColor),
                const SizedBox(width: 4),
                Text(
                  'ADDED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: greenColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
