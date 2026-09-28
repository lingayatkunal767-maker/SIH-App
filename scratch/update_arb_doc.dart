import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "documentProvisioning": "Document Provisioning",
    "nationalTribalScholarshipPortal": "NATIONAL TRIBAL SCHOLARSHIP PORTAL",
    "addDocuments": "Add Documents",
    "collectAndStoreDocs": "Collect and store your scholarship documents in one place.",
    "selectDocument": "Select Document",
    "targetDocument": "TARGET DOCUMENT",
    "selectTrustedMethod": "Select a trusted method to import this credential:",
    "digilockerPreferred": "DigiLocker",
    "preferred": "Preferred",
    "fetchOfficialRecord": "Fetch official record",
    "uploadPhoneFile": "Phone file or photo",
    "uploadedDocuments": "Uploaded Documents",
    "allVerified": "ALL VERIFIED",
    "incomeCertificate": "Income Certificate",
    "recentMarksheet": "Recent Marksheet",
    "readyLabel": "Ready",
    "storeInDigiVault": "Store in DigiVault",
    "nextButton": "Next"
  };

  final keysHi = {
    "documentProvisioning": "दस्तावेज़ प्रावधान",
    "nationalTribalScholarshipPortal": "राष्ट्रीय जनजातीय छात्रवृत्ति पोर्टल",
    "addDocuments": "दस्तावेज़ जोड़ें",
    "collectAndStoreDocs": "अपने छात्रवृत्ति दस्तावेज़ एक स्थान पर एकत्र और सहेजें।",
    "selectDocument": "दस्तावेज़ चुनें",
    "targetDocument": "लक्षित दस्तावेज़",
    "selectTrustedMethod": "इस प्रमाण पत्र को आयात करने के लिए एक विश्वसनीय विधि चुनें:",
    "digilockerPreferred": "डिजिलॉकर",
    "preferred": "प्राथमिकता",
    "fetchOfficialRecord": "आधिकारिक रिकॉर्ड प्राप्त करें",
    "uploadPhoneFile": "फोन फ़ाइल या फोटो",
    "uploadedDocuments": "अपलोड किए गए दस्तावेज़",
    "allVerified": "सभी सत्यापित",
    "incomeCertificate": "आय प्रमाण पत्र",
    "recentMarksheet": "नवीनतम मार्कशीट",
    "readyLabel": "तैयार",
    "storeInDigiVault": "डिजीवॉल्ट में सहेजें",
    "nextButton": "अगला"
  };

  final keysMr = {
    "documentProvisioning": "दस्तऐवज तरतूद",
    "nationalTribalScholarshipPortal": "राष्ट्रीय आदिवासी शिष्यवृत्ती पोर्टल",
    "addDocuments": "दस्तऐवज जोडा",
    "collectAndStoreDocs": "तुमचे शिष्यवृत्ती दस्तऐवज एकाच ठिकाणी गोळा करा आणि साठवा.",
    "selectDocument": "दस्तऐवज निवडा",
    "targetDocument": "लक्ष्य दस्तऐवज",
    "selectTrustedMethod": "हे प्रमाणपत्र आयात करण्यासाठी एक विश्वसनीय पद्धत निवडा:",
    "digilockerPreferred": "डिजिलॉकर",
    "preferred": "प्राधान्य",
    "fetchOfficialRecord": "अधिकृत रेकॉर्ड मिळवा",
    "uploadPhoneFile": "फोन फाइल किंवा फोटो",
    "uploadedDocuments": "अपलोड केलेले दस्तऐवज",
    "allVerified": "सर्व सत्यापित",
    "incomeCertificate": "उत्पन्न प्रमाणपत्र",
    "recentMarksheet": "अलीकडील मार्कशीट",
    "readyLabel": "तयार",
    "storeInDigiVault": "डिजीव्हॉल्टमध्ये जतन करा",
    "nextButton": "पुढे"
  };

  final keysTa = {
    "documentProvisioning": "ஆவண ஏற்பாடு",
    "nationalTribalScholarshipPortal": "தேசிய பழங்குடியினர் உதவித்தொகை தளம்",
    "addDocuments": "ஆவணங்களைச் சேர்க்கவும்",
    "collectAndStoreDocs": "உங்கள் உதவித்தொகை ஆவணங்களை ஒரே இடத்தில் சேகரித்து சேமிக்கவும்.",
    "selectDocument": "ஆவணத்தைத் தேர்ந்தெடுக்கவும்",
    "targetDocument": "இலக்கு ஆவணம்",
    "selectTrustedMethod": "இந்தச் சான்றிதழை இறக்குமதி செய்ய நம்பகமான முறையைத் தேர்ந்தெடுக்கவும்:",
    "digilockerPreferred": "டிஜிலாக்கர்",
    "preferred": "விருப்பமான",
    "fetchOfficialRecord": "அதிகாரப்பூர்வ பதிவைப் பெறுக",
    "uploadPhoneFile": "போன் கோப்பு அல்லது புகைப்படம்",
    "uploadedDocuments": "பதிவேற்றப்பட்ட ஆவணங்கள்",
    "allVerified": "அனைத்தும் சரிபார்க்கப்பட்டன",
    "incomeCertificate": "வருமான சான்றிதழ்",
    "recentMarksheet": "சமீபத்திய மதிப்பெண் சான்றிதழ்",
    "readyLabel": "தயார்",
    "storeInDigiVault": "டிஜிவால்ட்டில் சேமிக்கவும்",
    "nextButton": "அடுத்து"
  };

  final keysTe = {
    "documentProvisioning": "పత్రాల కేటాయింపు",
    "nationalTribalScholarshipPortal": "జాతీయ గిరిజన స్కాలర్‌షిప్ పోర్టల్",
    "addDocuments": "పత్రాలను జోడించండి",
    "collectAndStoreDocs": "మీ స్కాలర్‌షిప్ పత్రాలను ఒకే చోట సేకరించి నిల్వ చేయండి.",
    "selectDocument": "పత్రాన్ని ఎంచుకోండి",
    "targetDocument": "లక్ష్య పత్రం",
    "selectTrustedMethod": "ఈ ధృవీకరణ పత్రాన్ని దిగుమతి చేయడానికి నమ్మకమైన పద్ధతిని ఎంచుకోండి:",
    "digilockerPreferred": "డిజిలాకర్",
    "preferred": "ప్రాధాన్యత",
    "fetchOfficialRecord": "అధికారిక రికార్డు పొందండి",
    "uploadPhoneFile": "ఫోన్ ఫైల్ లేదా ఫోటో",
    "uploadedDocuments": "అప్‌లోడ్ చేసిన పత్రాలు",
    "allVerified": "అన్నీ ధృవీకరించబడ్డాయి",
    "incomeCertificate": "ఆదాయ ధృవీకరణ పత్రం",
    "recentMarksheet": "ఇటీవలి మార్కుల జాబితా",
    "readyLabel": "సిద్ధంగా ఉంది",
    "storeInDigiVault": "డిజివాల్ట్‌లో నిల్వ చేయండి",
    "nextButton": "తరువాత"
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
