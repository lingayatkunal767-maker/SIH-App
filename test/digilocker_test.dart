import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sih_app/features/verification/models/digilocker_models.dart';
import 'package:sih_app/features/verification/services/digilocker_service.dart';
import 'package:sih_app/features/verification/widgets/certificate_preview_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DigiLocker Models Tests', () {
    test('DigiLockerCertificate serialization and dual format conversion', () {
      final cert = DigiLockerCertificate(
        id: 'cert_123',
        uri: 'in.gov.tribal.caste-456',
        docType: 'CSTCR',
        docCategory: 'ST Caste Certificate',
        title: 'ST Caste Certificate',
        issuerName: 'Tribal Welfare Department',
        issuerId: 'in.gov.welfare',
        issueDate: '24/09/2021',
        certificateNumber: 'ST/MH/2021/8821',
        holderName: 'Rahul Gavit',
        category: 'Scheduled Tribe (Gond)',
        issuingAuthority: 'Competent Authority, Maharashtra',
        digitalSignatureHash: 'SHA256: 8e3c...7192 (MeitY Validated)',
        verifiedAt: '2026-10-02T12:00:00Z',
        isVerified: true,
      );

      // Verify JSON serialization
      final json = cert.toJson();
      expect(json['id'], 'cert_123');
      expect(json['docType'], 'CSTCR');
      expect(json['isVerified'], true);

      final fromJson = DigiLockerCertificate.fromJson(json);
      expect(fromJson.holderName, 'Rahul Gavit');
      expect(fromJson.certificateNumber, 'ST/MH/2021/8821');

      // Verify DigiVault Card Format
      final cardFormat = cert.toDigiVaultCardFormat();
      expect(cardFormat['title'], 'ST Caste Certificate');
      expect(cardFormat['status'], 'Verified');
      expect(cardFormat['cert_number'], 'ST/MH/2021/8821');
      expect(cardFormat['holder_name'], 'Rahul Gavit');
      expect(cardFormat['signature_hash'], contains('SHA256:'));

      // Verify legacy DigiVault doc format
      final legacyFormat = cert.toDigiVaultFormat();
      expect(legacyFormat['type'], 'ST Caste Certificate');
      expect(legacyFormat['is_digilocker'], true);
      expect(legacyFormat['is_verified'], true);
    });

    test('DigiLockerStudentPersona predefined ST scholars exist with required attributes', () {
      final personas = DigiLockerStudentPersona.samplePersonas;
      expect(personas.length, greaterThanOrEqualTo(3));

      final rahul = personas.firstWhere((p) => p.name.contains('Rahul Gavit'));
      expect(rahul.tribeCategory, contains('Gond'));
      expect(rahul.state, 'Maharashtra');
      expect(rahul.casteCertificateNo.isNotEmpty, true);
      expect(rahul.incomeCertificateNo.isNotEmpty, true);

      final pooja = personas.firstWhere((p) => p.name.contains('Pooja Madavi'));
      expect(pooja.tribeCategory, contains('Bhil'));
      expect(pooja.state, 'Madhya Pradesh');

      final birsa = personas.firstWhere((p) => p.name.contains('Birsa Soren'));
      expect(birsa.tribeCategory, contains('Santhal'));
      expect(birsa.state, 'Jharkhand');
    });
  });

  group('DigiLockerService Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('buildAuthorizationUrl generates valid OAuth 2.0 PKCE URL', () {
      final service = DigiLockerService();
      final url = service.buildAuthorizationUrl(state: 'test_state_123', codeChallenge: 'test_challenge_abc');

      expect(url.startsWith('https://'), true);
      expect(url.contains('client_id='), true);
      expect(url.contains('response_type=code'), true);
      expect(url.contains('state=test_state_123'), true);
      expect(url.contains('code_challenge=test_challenge_abc'), true);
    });

    test('verifyAndFetchRegistrationDocuments performs sandbox verification and saves to SharedPreferences', () async {
      final service = DigiLockerService();
      final persona = DigiLockerStudentPersona.samplePersonas.first;

      final results = await service.verifyAndFetchRegistrationDocuments(persona: persona);

      expect(results.containsKey('Aadhaar Identity'), true);
      expect(results.containsKey('ST Caste Certificate'), true);
      expect(results.containsKey('Income Certificate'), true);

      final prefs = await SharedPreferences.getInstance();

      // Check verification flags
      expect(prefs.getBool('is_digilocker_verified'), true);
      expect(prefs.getString('st_doc'), isNotNull);
      expect(prefs.getString('income_doc'), isNotNull);
      expect(prefs.getString('student_name'), persona.name);
      expect(prefs.getString('student_category'), persona.tribeCategory);

      // Check digivault_documents JSON
      final vaultJson = prefs.getString('digivault_documents');
      expect(vaultJson, isNotNull);
      expect(vaultJson, contains('Caste Certificate'));
      expect(vaultJson, contains('Income Certificate'));
      expect(vaultJson, contains('Aadhaar Card'));
    });

    test('fetchSingleDocument fetches requested document and appends to vault', () async {
      final service = DigiLockerService();
      final cert = await service.fetchSingleDocument(docCategory: 'Class XII Recent Marksheet');

      expect(cert.title, contains('Marksheet'));
      expect(cert.isVerified, true);
      expect(cert.digitalSignatureHash, contains('SHA256:'));

      final prefs = await SharedPreferences.getInstance();
      final vaultJson = prefs.getString('digivault_documents');
      expect(vaultJson, contains('Marksheet'));
    });

    test('validateDocumentStatus and validateAllVaultDocuments accurately detect existing vault documents', () async {
      final service = DigiLockerService();

      // 1. Before sync: no document should be fetched
      final initialValidation = await service.validateDocumentStatus('ST Caste Certificate');
      expect(initialValidation.isAlreadyFetched, false);
      expect(initialValidation.statusMessage, contains('not yet fetched'));

      // 2. Fetch registration documents
      final persona = DigiLockerStudentPersona.samplePersonas.first; // Rahul Gavit
      await service.verifyAndFetchRegistrationDocuments(persona: persona);

      // 3. After sync: ST Caste Certificate must be detected as already fetched
      final casteValidation = await service.validateDocumentStatus('ST Caste Certificate', expectedName: 'Rahul Gavit');
      expect(casteValidation.isAlreadyFetched, true);
      expect(casteValidation.certificateNumber, persona.casteCertificateNo);
      expect(casteValidation.issuerName, isNotEmpty);
      expect(casteValidation.validityDuration, contains('Permanent'));
      expect(casteValidation.isNameMatched, true);
      expect(casteValidation.statusMessage, contains('ST Scrutiny Act'));

      // 4. Income Certificate check
      final incomeValidation = await service.validateDocumentStatus('Income Certificate');
      expect(incomeValidation.isAlreadyFetched, true);
      expect(incomeValidation.certificateNumber, persona.incomeCertificateNo);
      expect(incomeValidation.validityDuration, contains('FY'));

      // 5. Test name mismatch flag
      final mismatchValidation = await service.validateDocumentStatus('ST Caste Certificate', expectedName: 'Suresh Patil');
      expect(mismatchValidation.isAlreadyFetched, true);
      expect(mismatchValidation.isNameMatched, false);
      expect(mismatchValidation.statusMessage, contains('differs from student profile'));

      // 6. Test validateAllVaultDocuments
      final allVault = await service.validateAllVaultDocuments(expectedName: 'Rahul Gavit');
      expect(allVault['Aadhaar Identity']?.isAlreadyFetched, true);
      expect(allVault['ST Caste Certificate']?.isAlreadyFetched, true);
      expect(allVault['Income Certificate']?.isAlreadyFetched, true);
      expect(allVault['Recent Marksheet']?.isAlreadyFetched, false);
    });
  });

  group('CertificatePreviewDialog Widget Tests', () {
    testWidgets('renders certificate preview dialog with holder info and signature hash', (WidgetTester tester) async {
      final cert = DigiLockerCertificate(
        id: 'cert_test',
        uri: 'in.gov.digilocker',
        docType: 'CSTCR',
        docCategory: 'ST Caste Certificate',
        title: 'ST Caste Certificate',
        issuerName: 'Tribal Welfare Department',
        issuerId: 'in.gov.welfare',
        issueDate: '24/09/2021',
        certificateNumber: 'ST/MH/2021/9999',
        holderName: 'Rahul Gavit',
        category: 'Scheduled Tribe (Gond)',
        issuingAuthority: 'Competent Authority, Maharashtra',
        digitalSignatureHash: 'SHA256: 9a8b7c6d (MeitY PKI Verified)',
        verifiedAt: '2026-10-02T12:00:00Z',
        isVerified: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CertificatePreviewDialog(certificate: cert),
          ),
        ),
      );

      expect(find.text('ST Caste Certificate'), findsWidgets);
      expect(find.text('Rahul Gavit'), findsOneWidget);
      expect(find.text('ST/MH/2021/9999'), findsOneWidget);
      expect(find.textContaining('MeitY PKI Verified'), findsOneWidget);
      expect(find.text('Verified Authentic'), findsOneWidget);
    });
  });
}
