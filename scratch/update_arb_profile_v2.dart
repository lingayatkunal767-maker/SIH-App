import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "motaStScholarship": "MOTA ST SCHOLARSHIP",
    "motaRegisteredScholar": "MOTA REGISTERED SCHOLAR",
    "profileInformation": "Profile Information",
    "verifiedViaDigiLocker": "Verified via DigiLocker & State Portal",
    "certified100": "100% Certified",
    "educationLabel": "EDUCATION",
    "institutionLabel": "INSTITUTION",
    "familyScholarship": "Family Scholarship",
    "familyScholarshipDesc": "View scholarships in your family",
    "trustVerification": "Trust & Verification",
    "trustVerificationDesc": "View verification status",
    "notificationsSettings": "Notifications",
    "notificationsSettingsDesc": "Scholarship alerts and updates",
    "settingsLabel": "Settings",
    "settingsDesc": "App preferences",
    "ministryOfTribalAffairs": "MINISTRY OF TRIBAL AFFAIRS • GOVT OF INDIA",
    "class12Text": "Class 12 (Higher Secondary)",
    "govtTribalSchool": "Govt. Tribal Higher Secondary School"
  };

  final keysHi = {
    "motaStScholarship": "मोटा एसटी छात्रवृत्ति",
    "motaRegisteredScholar": "मोटा पंजीकृत विद्वान",
    "profileInformation": "प्रोफ़ाइल जानकारी",
    "verifiedViaDigiLocker": "डिजिलॉकर और राज्य पोर्टल के माध्यम से सत्यापित",
    "certified100": "100% प्रमाणित",
    "educationLabel": "शिक्षा",
    "institutionLabel": "संस्थान",
    "familyScholarship": "पारिवारिक छात्रवृत्ति",
    "familyScholarshipDesc": "अपने परिवार में छात्रवृत्ति देखें",
    "trustVerification": "विश्वास और सत्यापन",
    "trustVerificationDesc": "सत्यापन स्थिति देखें",
    "notificationsSettings": "सूचनाएं",
    "notificationsSettingsDesc": "छात्रवृत्ति अलर्ट और अपडेट",
    "settingsLabel": "सेटिंग्स",
    "settingsDesc": "ऐप प्राथमिकताएं",
    "ministryOfTribalAffairs": "जनजातीय कार्य मंत्रालय • भारत सरकार",
    "class12Text": "कक्षा 12 (उच्चतर माध्यमिक)",
    "govtTribalSchool": "सरकारी जनजातीय उच्चतर माध्यमिक विद्यालय"
  };

  final keysMr = {
    "motaStScholarship": "मोटा एसटी शिष्यवृत्ती",
    "motaRegisteredScholar": "मोटा नोंदणीकृत अभ्यासक",
    "profileInformation": "प्रोफाइल माहिती",
    "verifiedViaDigiLocker": "डिजिलॉकर आणि राज्य पोर्टलद्वारे सत्यापित",
    "certified100": "100% प्रमाणित",
    "educationLabel": "शिक्षण",
    "institutionLabel": "संस्था",
    "familyScholarship": "कौटुंबिक शिष्यवृत्ती",
    "familyScholarshipDesc": "तुमच्या कुटुंबातील शिष्यवृत्ती पहा",
    "trustVerification": "विश्वास आणि सत्यापन",
    "trustVerificationDesc": "सत्यापन स्थिती पहा",
    "notificationsSettings": "अधिसूचना",
    "notificationsSettingsDesc": "शिष्यवृत्ती अलर्ट आणि अद्यतने",
    "settingsLabel": "सेटिंग्ज",
    "settingsDesc": "अॅप प्राधान्ये",
    "ministryOfTribalAffairs": "आदिवासी कार्य मंत्रालय • भारत सरकार",
    "class12Text": "इयत्ता 12 (उच्च माध्यमिक)",
    "govtTribalSchool": "शासकीय आदिवासी उच्च माध्यमिक विद्यालय"
  };

  final keysTa = {
    "motaStScholarship": "மோடா எஸ்டி உதவித்தொகை",
    "motaRegisteredScholar": "மோடா பதிவு செய்யப்பட்ட அறிஞர்",
    "profileInformation": "சுயவிவரத் தகவல்",
    "verifiedViaDigiLocker": "டிஜிலாக்கர் & மாநில போர்ட்டல் மூலம் சரிபார்க்கப்பட்டது",
    "certified100": "100% சான்றளிக்கப்பட்டது",
    "educationLabel": "கல்வி",
    "institutionLabel": "நிறுவனம்",
    "familyScholarship": "குடும்ப உதவித்தொகை",
    "familyScholarshipDesc": "உங்கள் குடும்பத்தில் உதவித்தொகைகளைக் காண்க",
    "trustVerification": "நம்பிக்கை மற்றும் சரிபார்ப்பு",
    "trustVerificationDesc": "சரிபார்ப்பு நிலையைக் காண்க",
    "notificationsSettings": "அறிவிப்புகள்",
    "notificationsSettingsDesc": "உதவித்தொகை எச்சரிக்கைகள் மற்றும் புதுப்பிப்புகள்",
    "settingsLabel": "அமைப்புகள்",
    "settingsDesc": "பயன்பாட்டு விருப்பத்தேர்வுகள்",
    "ministryOfTribalAffairs": "பழங்குடியினர் விவகார அமைச்சகம் • இந்திய அரசு",
    "class12Text": "வகுப்பு 12 (மேல்நிலை)",
    "govtTribalSchool": "அரசு பழங்குடியினர் மேல்நிலைப் பள்ளி"
  };

  final keysTe = {
    "motaStScholarship": "మోటా ఎస్టీ స్కాలర్‌షిప్",
    "motaRegisteredScholar": "మోటా నమోదిత స్కాలర్",
    "profileInformation": "ప్రొఫైల్ సమాచారం",
    "verifiedViaDigiLocker": "డిజిలాకర్ & రాష్ట్ర పోర్టల్ ద్వారా ధృవీకరించబడింది",
    "certified100": "100% ధృవీకరించబడింది",
    "educationLabel": "విద్య",
    "institutionLabel": "సంస్థ",
    "familyScholarship": "కుటుంబ స్కాలర్‌షిప్",
    "familyScholarshipDesc": "మీ కుటుంబంలో స్కాలర్‌షిప్‌లను వీక్షించండి",
    "trustVerification": "ట్రస్ట్ & వెరిఫికేషన్",
    "trustVerificationDesc": "ధృవీకరణ స్థితిని వీక్షించండి",
    "notificationsSettings": "నోటిఫికేషన్‌లు",
    "notificationsSettingsDesc": "స్కాలర్‌షిప్ హెచ్చరికలు మరియు నవీకరణలు",
    "settingsLabel": "సెట్టింగ్‌లు",
    "settingsDesc": "యాప్ ప్రాధాన్యతలు",
    "ministryOfTribalAffairs": "గిరిజన వ్యవహారాల మంత్రిత్వ శాఖ • భారత ప్రభుత్వం",
    "class12Text": "12 వ తరగతి (హయ్యర్ సెకండరీ)",
    "govtTribalSchool": "ప్రభుత్వ గిరిజన హయ్యర్ సెకండరీ పాఠశాల"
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
