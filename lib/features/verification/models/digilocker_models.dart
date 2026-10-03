// lib/features/verification/models/digilocker_models.dart

class DigiLockerUser {
  final String digiLockerId;
  final String name;
  final String dob;
  final String gender;
  final String mobile;
  final String maskedAadhaar;
  final String address;
  final bool isAadhaarLinked;

  const DigiLockerUser({
    required this.digiLockerId,
    required this.name,
    required this.dob,
    required this.gender,
    required this.mobile,
    required this.maskedAadhaar,
    required this.address,
    this.isAadhaarLinked = true,
  });

  factory DigiLockerUser.fromJson(Map<String, dynamic> json) {
    return DigiLockerUser(
      digiLockerId: json['digilockerid'] ?? json['digiLockerId'] ?? '',
      name: json['name'] ?? '',
      dob: json['dob'] ?? '',
      gender: json['gender'] ?? 'M',
      mobile: json['mobile'] ?? '',
      maskedAadhaar: json['maskedAadhaar'] ?? json['eaadhaar_num'] ?? 'XXXX-XXXX-4589',
      address: json['address'] ?? '',
      isAadhaarLinked: json['eaadhaar'] == 'Y' || json['isAadhaarLinked'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'digilockerid': digiLockerId,
      'name': name,
      'dob': dob,
      'gender': gender,
      'mobile': mobile,
      'maskedAadhaar': maskedAadhaar,
      'address': address,
      'isAadhaarLinked': isAadhaarLinked,
    };
  }
}

class DigiLockerCertificate {
  final String id;
  final String uri;
  final String docType;
  final String docCategory; // 'Aadhaar Identity', 'ST Caste Certificate', 'Income Certificate', etc.
  final String title;
  final String issuerName;
  final String issuerId;
  final String issueDate;
  final String certificateNumber;
  final String holderName;
  final String category; // e.g., 'Scheduled Tribe (Gond)'
  final String issuingAuthority;
  final String digitalSignatureHash;
  final String verifiedAt;
  final bool isVerified;
  final Map<String, dynamic> metadata;

  const DigiLockerCertificate({
    required this.id,
    required this.uri,
    required this.docType,
    required this.docCategory,
    required this.title,
    required this.issuerName,
    required this.issuerId,
    required this.issueDate,
    required this.certificateNumber,
    required this.holderName,
    required this.category,
    required this.issuingAuthority,
    required this.digitalSignatureHash,
    required this.verifiedAt,
    this.isVerified = true,
    this.metadata = const {},
  });

  factory DigiLockerCertificate.fromJson(Map<String, dynamic> json) {
    return DigiLockerCertificate(
      id: json['id'] ?? '',
      uri: json['uri'] ?? '',
      docType: json['docType'] ?? json['type'] ?? '',
      docCategory: json['docCategory'] ?? '',
      title: json['title'] ?? json['name'] ?? '',
      issuerName: json['issuerName'] ?? json['issuer'] ?? '',
      issuerId: json['issuerId'] ?? '',
      issueDate: json['issueDate'] ?? json['date'] ?? '',
      certificateNumber: json['certificateNumber'] ?? json['cert_number'] ?? '',
      holderName: json['holderName'] ?? json['holder_name'] ?? '',
      category: json['category'] ?? '',
      issuingAuthority: json['issuingAuthority'] ?? '',
      digitalSignatureHash: json['digitalSignatureHash'] ?? json['signature_hash'] ?? '',
      verifiedAt: json['verifiedAt'] ?? json['timestamp'] ?? '',
      isVerified: json['isVerified'] ?? true,
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uri': uri,
      'docType': docType,
      'docCategory': docCategory,
      'title': title,
      'issuerName': issuerName,
      'issuerId': issuerId,
      'issueDate': issueDate,
      'certificateNumber': certificateNumber,
      'holderName': holderName,
      'category': category,
      'issuingAuthority': issuingAuthority,
      'digitalSignatureHash': digitalSignatureHash,
      'verifiedAt': verifiedAt,
      'isVerified': isVerified,
      'metadata': metadata,
    };
  }

  /// Format compatible with 'digivault_documents' in DigivaultScreen
  Map<String, dynamic> toDigiVaultCardFormat() {
    return {
      'id': id,
      'title': title,
      'subtitle': issuerName,
      'status': 'Verified',
      'icon': _getIconCodePoint(docCategory),
      'is_digilocker': true,
      'cert_number': certificateNumber,
      'holder_name': holderName,
      'category': category,
      'issuing_authority': issuingAuthority,
      'signature_hash': digitalSignatureHash,
      'verified_at': verifiedAt,
      'uri': uri,
    };
  }

  /// Converts to legacy format compatible with 'digivault_docs' in SharedPreferences
  Map<String, dynamic> toDigiVaultFormat() {
    return {
      'type': docCategory,
      'stored_name': '$title (DigiLocker Verified)',
      'original_path': 'digilocker://$uri',
      'timestamp': verifiedAt,
      'is_digilocker': true,
      'is_verified': isVerified,
      'uri': uri,
      'cert_number': certificateNumber,
      'issuer': issuerName,
      'signature_hash': digitalSignatureHash,
      'holder_name': holderName,
      'category': category,
      'issuing_authority': issuingAuthority,
    };
  }

  static int _getIconCodePoint(String category) {
    if (category.contains('Caste')) return 0xe0d8; // Icons.badge_outlined
    if (category.contains('Income')) return 0xe040; // Icons.account_balance_outlined
    if (category.contains('Marksheet')) return 0xe559; // Icons.school_outlined
    if (category.contains('Aadhaar')) return 0xe577; // Icons.security
    return 0xe342; // Icons.insert_drive_file_outlined
  }
}

class DigiLockerOAuthToken {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String scope;
  final String digiLockerId;
  final DateTime issuedAt;

  const DigiLockerOAuthToken({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.scope,
    required this.digiLockerId,
    required this.issuedAt,
  });

  bool get isExpired => DateTime.now().difference(issuedAt).inSeconds >= expiresIn;

  factory DigiLockerOAuthToken.fromJson(Map<String, dynamic> json) {
    return DigiLockerOAuthToken(
      accessToken: json['access_token'] ?? '',
      tokenType: json['token_type'] ?? 'Bearer',
      expiresIn: json['expires_in'] is int ? json['expires_in'] : 3600,
      scope: json['scope'] ?? 'openid profile',
      digiLockerId: json['digilockerid'] ?? json['digiLockerId'] ?? '',
      issuedAt: DateTime.now(),
    );
  }
}

/// Pre-configured ST Scholar test personas aligned with API Setu Sandbox test cases
class DigiLockerStudentPersona {
  final String id;
  final String name;
  final String dob;
  final String gender;
  final String mobile;
  final String maskedAadhaar;
  final String tribeCategory;
  final String casteCertificateNo;
  final String incomeCertificateNo;
  final String annualIncome;
  final String state;
  final String district;
  final String issuingAuthority;
  final String photoUrl;

  const DigiLockerStudentPersona({
    required this.id,
    required this.name,
    required this.dob,
    required this.gender,
    required this.mobile,
    required this.maskedAadhaar,
    required this.tribeCategory,
    required this.casteCertificateNo,
    required this.incomeCertificateNo,
    required this.annualIncome,
    required this.state,
    required this.district,
    required this.issuingAuthority,
    required this.photoUrl,
  });

  static const List<DigiLockerStudentPersona> samplePersonas = [
    DigiLockerStudentPersona(
      id: 'ST_001',
      name: 'Rahul Gavit',
      dob: '15/08/2004',
      gender: 'Male',
      mobile: '9876543210',
      maskedAadhaar: 'XXXX-XXXX-4589',
      tribeCategory: 'Scheduled Tribe (Gond)',
      casteCertificateNo: 'ST/MH/2023/88491',
      incomeCertificateNo: 'INC/MH/2024/11942',
      annualIncome: '₹ 1,20,000 / year',
      state: 'Maharashtra',
      district: 'Nandurbar',
      issuingAuthority: 'Sub-Divisional Officer & Magistrate, Nandurbar',
      photoUrl: '',
    ),
    DigiLockerStudentPersona(
      id: 'ST_002',
      name: 'Pooja Madavi',
      dob: '22/11/2003',
      gender: 'Female',
      mobile: '9823012345',
      maskedAadhaar: 'XXXX-XXXX-9124',
      tribeCategory: 'Scheduled Tribe (Bhil)',
      casteCertificateNo: 'ST/MP/2022/41029',
      incomeCertificateNo: 'INC/MP/2024/77412',
      annualIncome: '₹ 95,000 / year',
      state: 'Madhya Pradesh',
      district: 'Jhabua',
      issuingAuthority: 'Revenue Authority & Caste Scrutiny Committee, Jhabua',
      photoUrl: '',
    ),
    DigiLockerStudentPersona(
      id: 'ST_003',
      name: 'Birsa Soren',
      dob: '05/03/2005',
      gender: 'Male',
      mobile: '9711098765',
      maskedAadhaar: 'XXXX-XXXX-6321',
      tribeCategory: 'Scheduled Tribe (Santhal)',
      casteCertificateNo: 'ST/JH/2024/10492',
      incomeCertificateNo: 'INC/JH/2024/55321',
      annualIncome: '₹ 1,40,000 / year',
      state: 'Jharkhand',
      district: 'Dumka',
      issuingAuthority: 'Sub-Divisional Officer, Dumka',
      photoUrl: '',
    ),
  ];
}

/// Result of validating a document against DigiVault and DigiLocker standards
class DigiLockerValidationResult {
  final bool isAlreadyFetched;
  final bool isValid;
  final String? certificateNumber;
  final String? issueDate;
  final String? issuerName;
  final String? holderName;
  final String? category;
  final bool isNameMatched;
  final String statusMessage;
  final String validityDuration;
  final String digitalSignatureHash;
  final DateTime? verifiedAt;

  const DigiLockerValidationResult({
    required this.isAlreadyFetched,
    required this.isValid,
    this.certificateNumber,
    this.issueDate,
    this.issuerName,
    this.holderName,
    this.category,
    this.isNameMatched = true,
    required this.statusMessage,
    this.validityDuration = 'Permanent Validity',
    this.digitalSignatureHash = '',
    this.verifiedAt,
  });

  factory DigiLockerValidationResult.notFetched(String docType) {
    return DigiLockerValidationResult(
      isAlreadyFetched: false,
      isValid: false,
      statusMessage: '$docType is not yet fetched from DigiLocker.',
    );
  }
}
