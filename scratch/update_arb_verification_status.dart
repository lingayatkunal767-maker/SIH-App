import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "ministryOfTribalAffairsSubtitle": "MINISTRY OF TRIBAL AFFAIRS",
    "officialStudentRecord": "OFFICIAL STUDENT RECORD",
    "verificationStatusTitle": "Verification Status",
    "verificationStatusDesc": "Official verification status of your scholarship profile credentials.",
    "identityLabel": "Identity",
    "stCertificateLabel": "ST Certificate",
    "familyIncomeLabel": "Family Income",
    "domicileLabel": "Domicile",
    "bankDbtLabel": "Bank / DBT",
    "verifiedCredentialsAuthenticated": "Verified credentials are authenticated through national and state registries via DigiLocker."
  };

  final keysHi = {
    "ministryOfTribalAffairsSubtitle": "जनजातीय कार्य मंत्रालय",
    "officialStudentRecord": "आधिकारिक छात्र रिकॉर्ड",
    "verificationStatusTitle": "सत्यापन स्थिति",
    "verificationStatusDesc": "आपकी छात्रवृत्ति प्रोफ़ाइल क्रेडेंशियल्स की आधिकारिक सत्यापन स्थिति।",
    "identityLabel": "पहचान",
    "stCertificateLabel": "एसटी प्रमाणपत्र",
    "familyIncomeLabel": "पारिवारिक आय",
    "domicileLabel": "अधिवास",
    "bankDbtLabel": "बैंक / डीबीटी",
    "verifiedCredentialsAuthenticated": "सत्यापित क्रेडेंशियल्स को डिजिलॉकर के माध्यम से राष्ट्रीय और राज्य रजिस्ट्रियों द्वारा प्रमाणित किया जाता है।"
  };

  final keysMr = {
    "ministryOfTribalAffairsSubtitle": "आदिवासी कार्य मंत्रालय",
    "officialStudentRecord": "अधिकृत विद्यार्थी रेकॉर्ड",
    "verificationStatusTitle": "सत्यापन स्थिती",
    "verificationStatusDesc": "तुमच्या शिष्यवृत्ती प्रोफाइल क्रेडेंशियल्सची अधिकृत सत्यापन स्थिती.",
    "identityLabel": "ओळख",
    "stCertificateLabel": "एसटी प्रमाणपत्र",
    "familyIncomeLabel": "कौटुंबिक उत्पन्न",
    "domicileLabel": "अधिवास",
    "bankDbtLabel": "बँक / डीबीटी",
    "verifiedCredentialsAuthenticated": "सत्यापित क्रेडेंशियल्स डिजिलॉकरद्वारे राष्ट्रीय आणि राज्य नोंदणीद्वारे प्रमाणित केले जातात."
  };

  final keysTa = {
    "ministryOfTribalAffairsSubtitle": "பழங்குடியினர் விவகார அமைச்சகம்",
    "officialStudentRecord": "அதிகாரப்பூர்வ மாணவர் பதிவு",
    "verificationStatusTitle": "சரிபார்ப்பு நிலை",
    "verificationStatusDesc": "உங்கள் உதவித்தொகை சுயவிவர நற்சான்றிதழ்களின் அதிகாரப்பூர்வ சரிபார்ப்பு நிலை.",
    "identityLabel": "அடையாளம்",
    "stCertificateLabel": "எஸ்டி சான்றிதழ்",
    "familyIncomeLabel": "குடும்ப வருமானம்",
    "domicileLabel": "குடியிருப்பு",
    "bankDbtLabel": "வங்கி / டிபிடி",
    "verifiedCredentialsAuthenticated": "சரிபார்க்கப்பட்ட நற்சான்றிதழ்கள் டிஜிலாக்கர் மூலம் தேசிய மற்றும் மாநில பதிவேடுகள் மூலம் அங்கீகரிக்கப்படுகின்றன."
  };

  final keysTe = {
    "ministryOfTribalAffairsSubtitle": "గిరిజన వ్యవహారాల మంత్రిత్వ శాఖ",
    "officialStudentRecord": "అధికారిక విద్యార్థి రికార్డు",
    "verificationStatusTitle": "ధృవీకరణ స్థితి",
    "verificationStatusDesc": "మీ స్కాలర్‌షిప్ ప్రొఫైల్ ఆధారాల అధికారిక ధృవీకరణ స్థితి.",
    "identityLabel": "గుర్తింపు",
    "stCertificateLabel": "ఎస్టీ సర్టిఫికేట్",
    "familyIncomeLabel": "కుటుంబ ఆదాయం",
    "domicileLabel": "నివాసం",
    "bankDbtLabel": "బ్యాంక్ / DBT",
    "verifiedCredentialsAuthenticated": "ధృవీకరించబడిన ఆధారాలు డిజిలాకర్ ద్వారా జాతీయ మరియు రాష్ట్ర రిజిస్ట్రీల ద్వారా ప్రామాణీకరించబడతాయి."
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
