import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "createProfile": "Create Profile",
    "yourDetails": "Your Details",
    "verifyProfileInfo": "Verify and complete your profile information",
    "fullName": "Full Name",
    "dateOfBirth": "Date of Birth",
    "gender": "Gender",
    "mobileNumber": "Mobile Number",
    "emailAddress": "Email Address",
    "enterEmailAddress": "Enter email address",
    "stateTitle": "State",
    "districtTitle": "District"
  };

  final keysHi = {
    "createProfile": "प्रोफ़ाइल बनाएँ",
    "yourDetails": "आपका विवरण",
    "verifyProfileInfo": "अपनी प्रोफ़ाइल जानकारी सत्यापित करें और पूर्ण करें",
    "fullName": "पूरा नाम",
    "dateOfBirth": "जन्म तिथि",
    "gender": "लिंग",
    "mobileNumber": "मोबाइल नंबर",
    "emailAddress": "ईमेल पता",
    "enterEmailAddress": "ईमेल पता दर्ज करें",
    "stateTitle": "राज्य",
    "districtTitle": "ज़िला"
  };

  final keysMr = {
    "createProfile": "प्रोफाइल तयार करा",
    "yourDetails": "तुमचे तपशील",
    "verifyProfileInfo": "तुमची प्रोफाइल माहिती सत्यापित करा आणि पूर्ण करा",
    "fullName": "पूर्ण नाव",
    "dateOfBirth": "जन्म तारीख",
    "gender": "लिंग",
    "mobileNumber": "मोबाईल नंबर",
    "emailAddress": "ईमेल पत्ता",
    "enterEmailAddress": "ईमेल पत्ता प्रविष्ट करा",
    "stateTitle": "राज्य",
    "districtTitle": "जिल्हा"
  };

  final keysTa = {
    "createProfile": "சுயவிவரத்தை உருவாக்கவும்",
    "yourDetails": "உங்கள் விவரங்கள்",
    "verifyProfileInfo": "உங்கள் சுயவிவரத் தகவலைச் சரிபார்த்து முடிக்கவும்",
    "fullName": "முழு பெயர்",
    "dateOfBirth": "பிறந்த தேதி",
    "gender": "பாலினம்",
    "mobileNumber": "அலைபேசி எண்",
    "emailAddress": "மின்னஞ்சல் முகவரி",
    "enterEmailAddress": "மின்னஞ்சல் முகவரியை உள்ளிடவும்",
    "stateTitle": "மாநிலம்",
    "districtTitle": "மாவட்டம்"
  };

  final keysTe = {
    "createProfile": "ప్రొఫైల్‌ను సృష్టించండి",
    "yourDetails": "మీ వివరాలు",
    "verifyProfileInfo": "మీ ప్రొఫైల్ సమాచారాన్ని ధృవీకరించండి మరియు పూర్తి చేయండి",
    "fullName": "పూర్తి పేరు",
    "dateOfBirth": "పుట్టిన తేదీ",
    "gender": "లింగం",
    "mobileNumber": "మొబైల్ నంబర్",
    "emailAddress": "ఇమెయిల్ చిరునామా",
    "enterEmailAddress": "ఇమెయిల్ చిరునామాను నమోదు చేయండి",
    "stateTitle": "రాష్ట్రం",
    "districtTitle": "జిల్లా"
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
