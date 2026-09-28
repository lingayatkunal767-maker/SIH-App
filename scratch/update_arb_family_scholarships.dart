import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "backToProfile": "Back to Profile",
    "rationIdLabel": "RATION ID: MH-NDB-4921",
    "householdEntitlementLedger": "HOUSEHOLD ENTITLEMENT LEDGER",
    "fy2024_25": "FY 2024-25",
    "totalDisbursed": "TOTAL DISBURSED",
    "directToLinkedAccounts": "Direct to linked accounts",
    "pendingActions": "PENDING ACTIONS",
    "verificationUnderway": "Verification underway",
    "familyScholarshipsTitle": "Family Scholarships",
    "familyScholarshipsDesc": "Scholarships linked to your family ration record",
    "members4": "4 MEMBERS",
    "sisterLabel": "SISTER",
    "selfLabel": "SELF",
    "brotherLabel": "BROTHER",
    "receivingLabel": "RECEIVING",
    "inProcessLabel": "IN PROCESS",
    "preMatricScholarship": "Pre-Matric Scholarship",
    "postMatricScholarship": "Post-Matric Scholarship",
    "nationalOverseas": "National Overseas / Higher Education",
    "class10School": "Class 10 • Govt. Tribal High School",
    "class12School": "Class 12 • Govt. Tribal Higher Secondary",
    "undergrad1stYear": "Undergraduate 1st Year • Tribal University",
    "annualSanction": "ANNUAL SANCTION",
    "currentStage": "CURRENT STAGE",
    "verificationWithDistrictOfficer": "Verification with District Officer",
    "dataSyncedWithNationalPortal": "Data synced with National Tribal Scholarship Portal and State Civil Supplies Database."
  };

  final keysHi = {
    "backToProfile": "प्रोफ़ाइल पर वापस जाएं",
    "rationIdLabel": "राशन आईडी: MH-NDB-4921",
    "householdEntitlementLedger": "घरेलू पात्रता लेजर",
    "fy2024_25": "FY 2024-25",
    "totalDisbursed": "कुल वितरित",
    "directToLinkedAccounts": "लिंक किए गए खातों में प्रत्यक्ष",
    "pendingActions": "लंबित कार्रवाइयां",
    "verificationUnderway": "सत्यापन जारी है",
    "familyScholarshipsTitle": "पारिवारिक छात्रवृत्ति",
    "familyScholarshipsDesc": "आपके परिवार के राशन रिकॉर्ड से जुड़ी छात्रवृत्ति",
    "members4": "4 सदस्य",
    "sisterLabel": "बहन",
    "selfLabel": "स्वयं",
    "brotherLabel": "भाई",
    "receivingLabel": "प्राप्त हो रहा है",
    "inProcessLabel": "प्रक्रिया में",
    "preMatricScholarship": "प्री-मैट्रिक छात्रवृत्ति",
    "postMatricScholarship": "पोस्ट-मैट्रिक छात्रवृत्ति",
    "nationalOverseas": "राष्ट्रीय विदेशी / उच्च शिक्षा",
    "class10School": "कक्षा 10 • सरकारी जनजातीय उच्च विद्यालय",
    "class12School": "कक्षा 12 • सरकारी जनजातीय उच्चतर माध्यमिक",
    "undergrad1stYear": "स्नातक प्रथम वर्ष • जनजातीय विश्वविद्यालय",
    "annualSanction": "वार्षिक स्वीकृति",
    "currentStage": "वर्तमान चरण",
    "verificationWithDistrictOfficer": "जिला अधिकारी के साथ सत्यापन",
    "dataSyncedWithNationalPortal": "राष्ट्रीय जनजातीय छात्रवृत्ति पोर्टल और राज्य नागरिक आपूर्ति डेटाबेस के साथ डेटा सिंक किया गया।"
  };

  final keysMr = {
    "backToProfile": "प्रोफाइलवर परत जा",
    "rationIdLabel": "रेशन आयडी: MH-NDB-4921",
    "householdEntitlementLedger": "कौटुंबिक पात्रता लेजर",
    "fy2024_25": "FY 2024-25",
    "totalDisbursed": "एकूण वितरित",
    "directToLinkedAccounts": "लिंक केलेल्या खात्यांवर थेट",
    "pendingActions": "प्रलंबित कृती",
    "verificationUnderway": "सत्यापन सुरू आहे",
    "familyScholarshipsTitle": "कौटुंबिक शिष्यवृत्ती",
    "familyScholarshipsDesc": "तुमच्या कुटुंबाच्या रेशन रेकॉर्डशी लिंक केलेल्या शिष्यवृत्ती",
    "members4": "4 सदस्य",
    "sisterLabel": "बहीण",
    "selfLabel": "स्वतः",
    "brotherLabel": "भाऊ",
    "receivingLabel": "मिळत आहे",
    "inProcessLabel": "प्रक्रियेत",
    "preMatricScholarship": "प्री-मॅट्रिक शिष्यवृत्ती",
    "postMatricScholarship": "पोस्ट-मॅट्रिक शिष्यवृत्ती",
    "nationalOverseas": "राष्ट्रीय परदेशी / उच्च शिक्षण",
    "class10School": "इयत्ता 10 • शासकीय आदिवासी उच्च विद्यालय",
    "class12School": "इयत्ता 12 • शासकीय आदिवासी उच्च माध्यमिक",
    "undergrad1stYear": "पदवी प्रथम वर्ष • आदिवासी विद्यापीठ",
    "annualSanction": "वार्षिक मंजुरी",
    "currentStage": "वर्तमान टप्पा",
    "verificationWithDistrictOfficer": "जिल्हा अधिकाऱ्यासोबत सत्यापन",
    "dataSyncedWithNationalPortal": "राष्ट्रीय आदिवासी शिष्यवृत्ती पोर्टल आणि राज्य नागरी पुरवठा डेटाबेससह डेटा सिंक केला आहे."
  };

  final keysTa = {
    "backToProfile": "சுயவிவரத்திற்குத் திரும்பு",
    "rationIdLabel": "ரேஷன் ஐடி: MH-NDB-4921",
    "householdEntitlementLedger": "வீட்டு உரிமைப் பேரேடு",
    "fy2024_25": "FY 2024-25",
    "totalDisbursed": "மொத்தம் வழங்கப்பட்டது",
    "directToLinkedAccounts": "இணைக்கப்பட்ட கணக்குகளுக்கு நேரடி",
    "pendingActions": "நிலுவையிலுள்ள செயல்கள்",
    "verificationUnderway": "சரிபார்ப்பு நடந்து வருகிறது",
    "familyScholarshipsTitle": "குடும்ப உதவித்தொகைகள்",
    "familyScholarshipsDesc": "உங்கள் குடும்ப ரேஷன் பதிவுடன் இணைக்கப்பட்ட உதவித்தொகைகள்",
    "members4": "4 உறுப்பினர்கள்",
    "sisterLabel": "சகோதரி",
    "selfLabel": "சுய",
    "brotherLabel": "சகோதரர்",
    "receivingLabel": "பெறப்படுகிறது",
    "inProcessLabel": "செயல்பாட்டில்",
    "preMatricScholarship": "மெட்ரிக் முன் உதவித்தொகை",
    "postMatricScholarship": "மெட்ரிக் பிந்தைய உதவித்தொகை",
    "nationalOverseas": "தேசிய வெளிநாடு / உயர்கல்வி",
    "class10School": "வகுப்பு 10 • அரசு பழங்குடியினர் உயர்நிலைப் பள்ளி",
    "class12School": "வகுப்பு 12 • அரசு பழங்குடியினர் மேல்நிலை",
    "undergrad1stYear": "இளங்கலை 1ஆம் ஆண்டு • பழங்குடியினர் பல்கலைக்கழகம்",
    "annualSanction": "ஆண்டு ஒப்புதல்",
    "currentStage": "தற்போதைய நிலை",
    "verificationWithDistrictOfficer": "மாவட்ட அதிகாரியுடன் சரிபார்ப்பு",
    "dataSyncedWithNationalPortal": "தேசிய பழங்குடியினர் உதவித்தொகை போர்ட்டல் மற்றும் மாநில சிவில் சப்ளைஸ் தரவுத்தளத்துடன் தரவு ஒத்திசைக்கப்பட்டது."
  };

  final keysTe = {
    "backToProfile": "ప్రొఫైల్‌కు తిరిగి వెళ్లండి",
    "rationIdLabel": "రేషన్ ID: MH-NDB-4921",
    "householdEntitlementLedger": "కుటుంబ అర్హత లెడ్జర్",
    "fy2024_25": "FY 2024-25",
    "totalDisbursed": "మొత్తం పంపిణీ చేయబడింది",
    "directToLinkedAccounts": "లింక్ చేయబడిన ఖాతాలకు నేరుగా",
    "pendingActions": "పెండింగ్ చర్యలు",
    "verificationUnderway": "ధృవీకరణ జరుగుతోంది",
    "familyScholarshipsTitle": "కుటుంబ స్కాలర్‌షిప్‌లు",
    "familyScholarshipsDesc": "మీ కుటుంబ రేషన్ రికార్డ్‌కు లింక్ చేయబడిన స్కాలర్‌షిప్‌లు",
    "members4": "4 సభ్యులు",
    "sisterLabel": "సోదరి",
    "selfLabel": "స్వయం",
    "brotherLabel": "సోదరుడు",
    "receivingLabel": "పొందుతున్నారు",
    "inProcessLabel": "ప్రక్రియలో ఉంది",
    "preMatricScholarship": "ప్రీ-మెట్రిక్ స్కాలర్‌షిప్",
    "postMatricScholarship": "పోస్ట్-మెట్రిక్ స్కాలర్‌షిప్",
    "nationalOverseas": "నేషనల్ ఓవర్సీస్ / ఉన్నత విద్య",
    "class10School": "10 వ తరగతి • ప్రభుత్వ గిరిజన ఉన్నత పాఠశాల",
    "class12School": "12 వ తరగతి • ప్రభుత్వ గిరిజన ఉన్నత మాధ్యమిక",
    "undergrad1stYear": "అండర్ గ్రాడ్యుయేట్ 1వ సంవత్సరం • గిరిజన విశ్వవిద్యాలయం",
    "annualSanction": "వార్షిక మంజూరు",
    "currentStage": "ప్రస్తుత దశ",
    "verificationWithDistrictOfficer": "జిల్లా అధికారితో ధృవీకరణ",
    "dataSyncedWithNationalPortal": "నేషనల్ ట్రైబల్ స్కాలర్‌షిప్ పోర్టల్ మరియు స్టేట్ సివిల్ సప్లైస్ డేటాబేస్‌తో డేటా సమకాలీకరించబడింది."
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
