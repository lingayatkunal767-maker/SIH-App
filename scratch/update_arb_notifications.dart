import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "studentAlertsLabel": "STUDENT ALERTS",
    "notificationsTitle": "Notifications",
    "recentUpdatesLabel": "RECENT UPDATES",
    "notificationsDesc": "Important alerts and status updates for your scholarship applications.",
    "docNeedsCorrection": "Document needs correction",
    "docNeedsCorrectionDesc": "Your Income Certificate needs attention.",
    "fixIssue": "Fix Issue",
    "time2hAgo": "2h ago",
    "scholarshipApplication": "Scholarship application",
    "scholarshipAppDesc": "Your application status has changed.",
    "applicationDetails": "Application Details",
    "timeYesterday": "Yesterday",
    "dbtVerificationRequire": "DBT verification require",
    "dbtVerificationDesc": "Complete DBT verification to receive payments.",
    "dbtReadiness": "DBT Readiness",
    "time2DaysAgo": "2 days ago",
    "scholarshipDeadline": "Scholarship deadline",
    "scholarshipDeadlineDesc": "Your scholarship application deadline is approaching.",
    "scholarshipDetails": "Scholarship Details",
    "time3DaysAgo": "3 days ago",
    "alertsTriggeredByPortal": "Alerts are automatically triggered by the National Tribal Scholarship Portal."
  };

  final keysHi = {
    "studentAlertsLabel": "छात्र अलर्ट",
    "notificationsTitle": "सूचनाएं",
    "recentUpdatesLabel": "हाल के अपडेट",
    "notificationsDesc": "आपकी छात्रवृत्ति आवेदनों के लिए महत्वपूर्ण अलर्ट और स्थिति अपडेट।",
    "docNeedsCorrection": "दस्तावेज़ में सुधार की आवश्यकता है",
    "docNeedsCorrectionDesc": "आपके आय प्रमाण पत्र पर ध्यान देने की आवश्यकता है।",
    "fixIssue": "समस्या ठीक करें",
    "time2hAgo": "2 घंटे पहले",
    "scholarshipApplication": "छात्रवृत्ति आवेदन",
    "scholarshipAppDesc": "आपके आवेदन की स्थिति बदल गई है।",
    "applicationDetails": "आवेदन विवरण",
    "timeYesterday": "कल",
    "dbtVerificationRequire": "डीबीटी सत्यापन आवश्यक है",
    "dbtVerificationDesc": "भुगतान प्राप्त करने के लिए डीबीटी सत्यापन पूरा करें।",
    "dbtReadiness": "डीबीटी तैयारी",
    "time2DaysAgo": "2 दिन पहले",
    "scholarshipDeadline": "छात्रवृत्ति की समय सीमा",
    "scholarshipDeadlineDesc": "आपकी छात्रवृत्ति आवेदन की समय सीमा आ रही है।",
    "scholarshipDetails": "छात्रवृत्ति विवरण",
    "time3DaysAgo": "3 दिन पहले",
    "alertsTriggeredByPortal": "अलर्ट राष्ट्रीय जनजातीय छात्रवृत्ति पोर्टल द्वारा स्वचालित रूप से ट्रिगर किए जाते हैं।"
  };

  final keysMr = {
    "studentAlertsLabel": "विद्यार्थी अलर्ट",
    "notificationsTitle": "अधिसूचना",
    "recentUpdatesLabel": "अलीकडील अद्यतने",
    "notificationsDesc": "तुमच्या शिष्यवृत्ती अर्जांसाठी महत्त्वाचे अलर्ट आणि स्थिती अद्यतने.",
    "docNeedsCorrection": "दस्तऐवजात सुधारणा आवश्यक आहे",
    "docNeedsCorrectionDesc": "तुमच्या उत्पन्न प्रमाणपत्राकडे लक्ष देण्याची गरज आहे.",
    "fixIssue": "समस्या सोडवा",
    "time2hAgo": "2 तासांपूर्वी",
    "scholarshipApplication": "शिष्यवृत्ती अर्ज",
    "scholarshipAppDesc": "तुमच्या अर्जाची स्थिती बदलली आहे.",
    "applicationDetails": "अर्जाचे तपशील",
    "timeYesterday": "काल",
    "dbtVerificationRequire": "डीबीटी सत्यापन आवश्यक आहे",
    "dbtVerificationDesc": "पेमेंट प्राप्त करण्यासाठी डीबीटी सत्यापन पूर्ण करा.",
    "dbtReadiness": "डीबीटी सज्जता",
    "time2DaysAgo": "2 दिवसांपूर्वी",
    "scholarshipDeadline": "शिष्यवृत्तीची अंतिम मुदत",
    "scholarshipDeadlineDesc": "तुमच्या शिष्यवृत्ती अर्जाची अंतिम मुदत जवळ येत आहे.",
    "scholarshipDetails": "शिष्यवृत्ती तपशील",
    "time3DaysAgo": "3 दिवसांपूर्वी",
    "alertsTriggeredByPortal": "राष्ट्रीय आदिवासी शिष्यवृत्ती पोर्टलद्वारे अलर्ट स्वयंचलितपणे ट्रिगर केले जातात."
  };

  final keysTa = {
    "studentAlertsLabel": "மாணவர் எச்சரிக்கைகள்",
    "notificationsTitle": "அறிவிப்புகள்",
    "recentUpdatesLabel": "சமீபத்திய புதுப்பிப்புகள்",
    "notificationsDesc": "உங்கள் உதவித்தொகை விண்ணப்பங்களுக்கான முக்கியமான எச்சரிக்கைகள் மற்றும் நிலை புதுப்பிப்புகள்.",
    "docNeedsCorrection": "ஆவணத்தில் திருத்தம் தேவை",
    "docNeedsCorrectionDesc": "உங்கள் வருமானச் சான்றிதழில் கவனம் தேவை.",
    "fixIssue": "சிக்கலை சரிசெய்யவும்",
    "time2hAgo": "2 மணிநேரத்திற்கு முன்",
    "scholarshipApplication": "உதவித்தொகை விண்ணப்பம்",
    "scholarshipAppDesc": "உங்கள் விண்ணப்ப நிலை மாறிவிட்டது.",
    "applicationDetails": "விண்ணப்ப விவரங்கள்",
    "timeYesterday": "நேற்று",
    "dbtVerificationRequire": "டிபிடி சரிபார்ப்பு தேவை",
    "dbtVerificationDesc": "கட்டணங்களைப் பெற டிபிடி சரிபார்ப்பை முடிக்கவும்.",
    "dbtReadiness": "டிபிடி தயார்நிலை",
    "time2DaysAgo": "2 நாட்களுக்கு முன்",
    "scholarshipDeadline": "உதவித்தொகை காலக்கெடு",
    "scholarshipDeadlineDesc": "உங்கள் உதவித்தொகை விண்ணப்ப காலக்கெடு நெருங்குகிறது.",
    "scholarshipDetails": "உதவித்தொகை விவரங்கள்",
    "time3DaysAgo": "3 நாட்களுக்கு முன்",
    "alertsTriggeredByPortal": "தேசிய பழங்குடியினர் உதவித்தொகை போர்ட்டல் மூலம் எச்சரிக்கைகள் தானாகவே தூண்டப்படுகின்றன."
  };

  final keysTe = {
    "studentAlertsLabel": "విద్యార్థి హెచ్చరికలు",
    "notificationsTitle": "నోటిఫికేషన్‌లు",
    "recentUpdatesLabel": "ఇటీవలి నవీకరణలు",
    "notificationsDesc": "మీ స్కాలర్‌షిప్ దరఖాస్తుల కోసం ముఖ్యమైన హెచ్చరికలు మరియు స్థితి నవీకరణలు.",
    "docNeedsCorrection": "పత్రం సవరణ అవసరం",
    "docNeedsCorrectionDesc": "మీ ఆదాయ ధృవీకరణ పత్రంపై శ్రద్ధ అవసరం.",
    "fixIssue": "సమస్యను పరిష్కరించండి",
    "time2hAgo": "2 గంటల క్రితం",
    "scholarshipApplication": "స్కాలర్‌షిప్ దరఖాస్తు",
    "scholarshipAppDesc": "మీ దరఖాస్తు స్థితి మారింది.",
    "applicationDetails": "దరఖాస్తు వివరాలు",
    "timeYesterday": "నిన్న",
    "dbtVerificationRequire": "DBT ధృవీకరణ అవసరం",
    "dbtVerificationDesc": "చెల్లింపులను స్వీకరించడానికి DBT ధృవీకరణను పూర్తి చేయండి.",
    "dbtReadiness": "DBT సంసిద్ధత",
    "time2DaysAgo": "2 రోజుల క్రితం",
    "scholarshipDeadline": "స్కాలర్‌షిప్ గడువు",
    "scholarshipDeadlineDesc": "మీ స్కాలర్‌షిప్ దరఖాస్తు గడువు సమీపిస్తోంది.",
    "scholarshipDetails": "స్కాలర్‌షిప్ వివరాలు",
    "time3DaysAgo": "3 రోజుల క్రితం",
    "alertsTriggeredByPortal": "నేషనల్ ట్రైబల్ స్కాలర్‌షిప్ పోర్టల్ ద్వారా హెచ్చరికలు స్వయంచాలకంగా ట్రిగ్గర్ చేయబడతాయి."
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
