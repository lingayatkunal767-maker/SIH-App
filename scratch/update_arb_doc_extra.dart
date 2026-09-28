import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "docDeclaration": "Declaration",
    "docBonafide": "Bonafide Certificate",
    "docDomicileAndNationality": "Domicile and Nationality",
    "docRationCard": "Ration Card"
  };

  final keysHi = {
    "docDeclaration": "घोषणापत्र",
    "docBonafide": "बोनाफाइड सर्टिफिकेट",
    "docDomicileAndNationality": "अधिवास और राष्ट्रीयता",
    "docRationCard": "राशन कार्ड"
  };

  final keysMr = {
    "docDeclaration": "घोषणापत्र",
    "docBonafide": "बोनाफाईड प्रमाणपत्र",
    "docDomicileAndNationality": "अधिवास आणि राष्ट्रीयत्व",
    "docRationCard": "रेशन कार्ड"
  };

  final keysTa = {
    "docDeclaration": "பிரகடனம்",
    "docBonafide": "உண்மையான சான்றிதழ்",
    "docDomicileAndNationality": "குடியிருப்பு மற்றும் தேசியம்",
    "docRationCard": "ரேஷன் கார்டு"
  };

  final keysTe = {
    "docDeclaration": "డిక్లరేషన్",
    "docBonafide": "బోనఫైడ్ సర్టిఫికేట్",
    "docDomicileAndNationality": "నివాసం మరియు జాతీయత",
    "docRationCard": "రేషన్ కార్డు"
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
