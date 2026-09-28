import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "verifyYourIdentity": "Verify Your Identity",
    "stCertificate": "ST Certificate",
    "govIndiaVerification": "Government of India Verification",
    "verifiedBadge": "Verified",
    "verifyThroughDigilocker": "Verify through\nDigiLocker",
    "verifyAction": "Verify",
    "fetchCertDigilocker": "Fetch your official Scheduled Tribe certificate securely from DigiLocker",
    "stCasteCertificateTitle": "ST Caste Certificate",
    "digivaultStored": "DigiVault\nStored",
    "certificateNo": "Certificate No.",
    "issuedAuthority": "Issued Authority"
  };

  final keysHi = {
    "verifyYourIdentity": "अपनी पहचान सत्यापित करें",
    "stCertificate": "एसटी प्रमाणपत्र",
    "govIndiaVerification": "भारत सरकार सत्यापन",
    "verifiedBadge": "सत्यापित",
    "verifyThroughDigilocker": "डिजीलॉकर के\nमाध्यम से सत्यापित करें",
    "verifyAction": "सत्यापित करें",
    "fetchCertDigilocker": "डिजीलॉकर से अपना आधिकारिक अनुसूचित जनजाति प्रमाणपत्र सुरक्षित रूप से प्राप्त करें",
    "stCasteCertificateTitle": "एसटी जाति प्रमाणपत्र",
    "digivaultStored": "डिजीवॉल्ट\nमें सुरक्षित",
    "certificateNo": "प्रमाणपत्र क्र.",
    "issuedAuthority": "जारीकर्ता प्राधिकारी"
  };

  final keysMr = {
    "verifyYourIdentity": "तुमची ओळख सत्यापित करा",
    "stCertificate": "एसटी प्रमाणपत्र",
    "govIndiaVerification": "भारत सरकार सत्यापन",
    "verifiedBadge": "सत्यापित",
    "verifyThroughDigilocker": "डिजीलॉकरद्वारे\nसत्यापित करा",
    "verifyAction": "सत्यापित करा",
    "fetchCertDigilocker": "डिजीलॉकरवरून तुमचे अधिकृत अनुसूचित जमाती प्रमाणपत्र सुरक्षितपणे मिळवा",
    "stCasteCertificateTitle": "एसटी जात प्रमाणपत्र",
    "digivaultStored": "डिजीवॉल्ट\nमध्ये सुरक्षित",
    "certificateNo": "प्रमाणपत्र क्र.",
    "issuedAuthority": "जारीकर्ता प्राधिकरण"
  };

  final keysTa = {
    "verifyYourIdentity": "உங்கள் அடையாளத்தை சரிபார்க்கவும்",
    "stCertificate": "எஸ்டி சான்றிதழ்",
    "govIndiaVerification": "இந்திய அரசு சரிபார்ப்பு",
    "verifiedBadge": "சரிபார்க்கப்பட்டது",
    "verifyThroughDigilocker": "டிஜிலாக்கர் மூலம்\nசரிபார்க்கவும்",
    "verifyAction": "சரிபார்",
    "fetchCertDigilocker": "டிஜிலாக்கரிலிருந்து உங்கள் அதிகாரப்பூர்வ எஸ்டி சான்றிதழைப் பாதுகாப்பாகப் பெறவும்",
    "stCasteCertificateTitle": "எஸ்டி சாதி சான்றிதழ்",
    "digivaultStored": "டிஜிவால்ட்\nசேமிக்கப்பட்டது",
    "certificateNo": "சான்றிதழ் எண்",
    "issuedAuthority": "வழங்கிய அதிகாரம்"
  };

  final keysTe = {
    "verifyYourIdentity": "మీ గుర్తింపును ధృవీకరించండి",
    "stCertificate": "ఎస్టీ ధృవీకరణ పత్రం",
    "govIndiaVerification": "భారత ప్రభుత్వ ధృవీకరణ",
    "verifiedBadge": "ధృవీకరించబడింది",
    "verifyThroughDigilocker": "డిజిలాకర్ ద్వారా\nధృవీకరించండి",
    "verifyAction": "ధృవీకరించు",
    "fetchCertDigilocker": "డిజిలాకర్ నుండి మీ అధికారిక ఎస్టీ ధృవీకరణ పత్రాన్ని సురక్షితంగా పొందండి",
    "stCasteCertificateTitle": "ఎస్టీ కుల ధృవీకరణ పత్రం",
    "digivaultStored": "డిజివాల్ట్‌లో\nనిల్వ చేయబడింది",
    "certificateNo": "ధృవీకరణ పత్రం నెం.",
    "issuedAuthority": "జారీ చేసిన అధికారి"
  };

  final langs = {
    'en': keysEn,
    'hi': keysHi,
    'mr': keysMr,
    'ta': keysTa,
    'te': keysTe,
  };

  final dir = Directory('l10n');
  for (final lang in langs.keys) {
    final file = File('${dir.path}/app_$lang.arb');
    if (file.existsSync()) {
      final content = file.readAsStringSync();
      final Map<String, dynamic> json = jsonDecode(content);
      json.addAll(langs[lang]!);
      
      const encoder = JsonEncoder.withIndent('  ');
      file.writeAsStringSync(encoder.convert(json));
      print('Updated app_$lang.arb');
    }
  }
}
