import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "preferencesSupportLabel": "PREFERENCES & SUPPORT",
    "settingsDescLong": "Manage your app language, notifications, and support.",
    "languageLabel": "Language",
    "regionalDisplayPref": "Regional display preference",
    "privacyLabel": "Privacy",
    "dataPermissions": "Data & Permissions",
    "helpSupportLabel": "Help & Support",
    "askJagoFaqs": "Ask JAGO & FAQs",
    "aboutLabel": "About",
    "unifiedPortal": "Unified Scholarship Portal",
    "sessionLabel": "SESSION",
    "logOutLabel": "Log Out",
    "signOutSession": "Sign out of scholarship session",
    "securedPortal": "SECURED NATIONAL TRIBAL SCHOLARSHIP PORTAL",
    "motaGovIndia": "Ministry of Tribal Affairs • Government of India",
    "v240Mota": "v2.4.0 (MoTA)"
  };

  final keysHi = {
    "preferencesSupportLabel": "प्राथमिकताएं और समर्थन",
    "settingsDescLong": "अपनी ऐप भाषा, सूचनाएं और समर्थन प्रबंधित करें।",
    "languageLabel": "भाषा",
    "regionalDisplayPref": "क्षेत्रीय प्रदर्शन प्राथमिकता",
    "privacyLabel": "गोपनीयता",
    "dataPermissions": "डेटा और अनुमतियां",
    "helpSupportLabel": "सहायता और समर्थन",
    "askJagoFaqs": "जागो से पूछें और अक्सर पूछे जाने वाले प्रश्न",
    "aboutLabel": "के बारे में",
    "unifiedPortal": "एकीकृत छात्रवृत्ति पोर्टल",
    "sessionLabel": "सत्र",
    "logOutLabel": "लॉग आउट",
    "signOutSession": "छात्रवृत्ति सत्र से साइन आउट करें",
    "securedPortal": "सुरक्षित राष्ट्रीय जनजातीय छात्रवृत्ति पोर्टल",
    "motaGovIndia": "जनजातीय कार्य मंत्रालय • भारत सरकार",
    "v240Mota": "v2.4.0 (MoTA)"
  };

  final keysMr = {
    "preferencesSupportLabel": "प्राधान्ये आणि समर्थन",
    "settingsDescLong": "तुमची अ‍ॅप भाषा, सूचना आणि समर्थन व्यवस्थापित करा.",
    "languageLabel": "भाषा",
    "regionalDisplayPref": "प्रादेशिक प्रदर्शन प्राधान्य",
    "privacyLabel": "गोपनीयता",
    "dataPermissions": "डेटा आणि परवानग्या",
    "helpSupportLabel": "मदत आणि समर्थन",
    "askJagoFaqs": "जागोला विचारा आणि वारंवार विचारले जाणारे प्रश्न",
    "aboutLabel": "विषयी",
    "unifiedPortal": "युनिफाइड स्कॉलरशिप पोर्टल",
    "sessionLabel": "सत्र",
    "logOutLabel": "लॉग आउट",
    "signOutSession": "शिष्यवृत्ती सत्रातून साइन आउट करा",
    "securedPortal": "सुरक्षित राष्ट्रीय आदिवासी शिष्यवृत्ती पोर्टल",
    "motaGovIndia": "आदिवासी कार्य मंत्रालय • भारत सरकार",
    "v240Mota": "v2.4.0 (MoTA)"
  };

  final keysTa = {
    "preferencesSupportLabel": "விருப்பத்தேர்வுகள் & ஆதரவு",
    "settingsDescLong": "உங்கள் பயன்பாட்டு மொழி, அறிவிப்புகள் மற்றும் ஆதரவை நிர்வகிக்கவும்.",
    "languageLabel": "மொழி",
    "regionalDisplayPref": "பிராந்திய காட்சி விருப்பம்",
    "privacyLabel": "தனியுரிமை",
    "dataPermissions": "தரவு & அனுமதிகள்",
    "helpSupportLabel": "உதவி & ஆதரவு",
    "askJagoFaqs": "ஜாகோவிடம் கேளுங்கள் & அடிக்கடி கேட்கப்படும் கேள்விகள்",
    "aboutLabel": "பற்றி",
    "unifiedPortal": "ஒருங்கிணைந்த உதவித்தொகை போர்டல்",
    "sessionLabel": "அமர்வு",
    "logOutLabel": "வெளியேறு",
    "signOutSession": "உதவித்தொகை அமர்விலிருந்து வெளியேறவும்",
    "securedPortal": "பாதுகாக்கப்பட்ட தேசிய பழங்குடியினர் உதவித்தொகை போர்டல்",
    "motaGovIndia": "பழங்குடியினர் விவகார அமைச்சகம் • இந்திய அரசு",
    "v240Mota": "v2.4.0 (MoTA)"
  };

  final keysTe = {
    "preferencesSupportLabel": "ప్రాధాన్యతలు & మద్దతు",
    "settingsDescLong": "మీ యాప్ భాష, నోటిఫికేషన్‌లు మరియు మద్దతును నిర్వహించండి.",
    "languageLabel": "భాష",
    "regionalDisplayPref": "ప్రాంతీయ ప్రదర్శన ప్రాధాన్యత",
    "privacyLabel": "గోప్యత",
    "dataPermissions": "డేటా & అనుమతులు",
    "helpSupportLabel": "సహాయం & మద్దతు",
    "askJagoFaqs": "జాగోని అడగండి & తరచుగా అడిగే ప్రశ్నలు",
    "aboutLabel": "గురించి",
    "unifiedPortal": "యూనిఫైడ్ స్కాలర్‌షిప్ పోర్టల్",
    "sessionLabel": "సెషన్",
    "logOutLabel": "లాగ్ అవుట్",
    "signOutSession": "స్కాలర్‌షిప్ సెషన్ నుండి సైన్ అవుట్ చేయండి",
    "securedPortal": "సురక్షిత నేషనల్ ట్రైబల్ స్కాలర్‌షిప్ పోర్టల్",
    "motaGovIndia": "గిరిజన వ్యవహారాల మంత్రిత్వ శాఖ • భారత ప్రభుత్వం",
    "v240Mota": "v2.4.0 (MoTA)"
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
