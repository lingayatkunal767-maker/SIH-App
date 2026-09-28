import 'dart:io';
import 'dart:convert';

void main() {
  final keysEn = {
    "step2Of4ScholarVerification": "STEP 2 OF 4 • SCHOLAR VERIFICATION",
    "yourInformationTitle": "Your Information",
    "completeYourInfoToContinue": "Complete your information to continue",
    "scholarProfileDetails": "Scholar Profile Details",
    "preFilledOfficialScholarInfo": "Pre-filled official scholar information from Digital Passport & DigiVault",
    "scholarNameLabel": "Scholar Name",
    "dobLabel": "Date of Birth",
    "genderLabel": "Gender",
    "stTribeCommunityLabel": "ST Tribe Community",
    "stateDomicileLabel": "State Domicile",
    "priorQualificationLabel": "Prior Qualification",
    "qualifyingInstitutionLabel": "Qualifying Institution",
    "annualFamilyIncomeLabel": "Annual Family Income",
    "requiredInformationLabel": "Required Information",
    "fillRemainingDetails": "Please fill in the remaining details for scholarship processing and DBT bank transfer",
    "mobileNumberLabel": "Mobile Number",
    "emailAddressLabel": "Email Address",
    "currentAddressLabel": "Current Address",
    "courseYearOfStudyLabel": "Course / Year of Study",
    "bankDbtDetailsLabel": "Bank & DBT Details (For Direct Benefit Transfer)",
    "ensureAadhaarSeeded": "Ensure this bank account is Aadhaar-seeded for smooth DBT disbursal.",
    "bankAccountNumberLabel": "Bank Account Number",
    "confirmBankAccountNumberLabel": "Confirm Bank Account Number",
    "ifscCodeLabel": "IFSC Code",
    "bankNameLabel": "Bank Name",
    "accountHolderNameLabel": "Account Holder Name",
    "mustMatchStudentName": "Must match student name exactly as verified above",
    "saveAndContinueLabel": "Save & Continue",
    "infoVerifiedUnderNationalTribal": "Information verified under National Tribal Digital Framework • Bank details protected by NPCI DBT protocols",
    "autoDetectedLabel": "AUTO-DETECTED"
  };

  final keysHi = {
    "step2Of4ScholarVerification": "चरण 2 का 4 • छात्र सत्यापन",
    "yourInformationTitle": "आपकी जानकारी",
    "completeYourInfoToContinue": "जारी रखने के लिए अपनी जानकारी पूरी करें",
    "scholarProfileDetails": "छात्र प्रोफ़ाइल विवरण",
    "preFilledOfficialScholarInfo": "डिजिटल पासपोर्ट और डिजीवाल्ट से पूर्व-भरी गई आधिकारिक छात्र जानकारी",
    "scholarNameLabel": "छात्र का नाम",
    "dobLabel": "जन्म तिथि",
    "genderLabel": "लिंग",
    "stTribeCommunityLabel": "एसटी जनजाति समुदाय",
    "stateDomicileLabel": "राज्य अधिवास",
    "priorQualificationLabel": "पूर्व योग्यता",
    "qualifyingInstitutionLabel": "योग्यता संस्थान",
    "annualFamilyIncomeLabel": "वार्षिक पारिवारिक आय",
    "requiredInformationLabel": "आवश्यक जानकारी",
    "fillRemainingDetails": "कृपया छात्रवृत्ति प्रसंस्करण और डीबीटी बैंक हस्तांतरण के लिए शेष विवरण भरें",
    "mobileNumberLabel": "मोबाइल नंबर",
    "emailAddressLabel": "ईमेल पता",
    "currentAddressLabel": "वर्तमान पता",
    "courseYearOfStudyLabel": "पाठ्यक्रम / अध्ययन का वर्ष",
    "bankDbtDetailsLabel": "बैंक और डीबीटी विवरण (प्रत्यक्ष लाभ हस्तांतरण के लिए)",
    "ensureAadhaarSeeded": "सुनिश्चित करें कि यह बैंक खाता सुचारू डीबीटी संवितरण के लिए आधार-सीडेड है।",
    "bankAccountNumberLabel": "बैंक खाता संख्या",
    "confirmBankAccountNumberLabel": "बैंक खाता संख्या की पुष्टि करें",
    "ifscCodeLabel": "आईएफएससी कोड",
    "bankNameLabel": "बैंक का नाम",
    "accountHolderNameLabel": "खाताधारक का नाम",
    "mustMatchStudentName": "ऊपर सत्यापित के रूप में छात्र के नाम से बिल्कुल मेल खाना चाहिए",
    "saveAndContinueLabel": "सहेजें और जारी रखें",
    "infoVerifiedUnderNationalTribal": "राष्ट्रीय जनजातीय डिजिटल फ्रेमवर्क के तहत सत्यापित जानकारी • एनपीसीआई डीबीटी प्रोटोकॉल द्वारा संरक्षित बैंक विवरण",
    "autoDetectedLabel": "स्वतः पता लगाया गया"
  };

  final keysMr = {
    "step2Of4ScholarVerification": "पायरी 2 पैकी 4 • विद्यार्थी पडताळणी",
    "yourInformationTitle": "तुमची माहिती",
    "completeYourInfoToContinue": "सुरू ठेवण्यासाठी तुमची माहिती पूर्ण करा",
    "scholarProfileDetails": "विद्यार्थी प्रोफाइल तपशील",
    "preFilledOfficialScholarInfo": "डिजिटल पासपोर्ट आणि डिजीवॉल्ट मधील पूर्व-भरलेली अधिकृत विद्यार्थी माहिती",
    "scholarNameLabel": "विद्यार्थ्याचे नाव",
    "dobLabel": "जन्मतारीख",
    "genderLabel": "लिंग",
    "stTribeCommunityLabel": "एसटी जमात समुदाय",
    "stateDomicileLabel": "राज्य अधिवास",
    "priorQualificationLabel": "पूर्व पात्रता",
    "qualifyingInstitutionLabel": "पात्रता संस्था",
    "annualFamilyIncomeLabel": "वार्षिक कौटुंबिक उत्पन्न",
    "requiredInformationLabel": "आवश्यक माहिती",
    "fillRemainingDetails": "शिष्यवृत्ती प्रक्रिया आणि डीबीटी बँक हस्तांतरणासाठी कृपया उर्वरित तपशील भरा",
    "mobileNumberLabel": "मोबाईल नंबर",
    "emailAddressLabel": "ईमेल पत्ता",
    "currentAddressLabel": "सध्याचा पत्ता",
    "courseYearOfStudyLabel": "अभ्यासक्रम / अभ्यासाचे वर्ष",
    "bankDbtDetailsLabel": "बँक आणि डीबीटी तपशील (थेट लाभ हस्तांतरणासाठी)",
    "ensureAadhaarSeeded": "सुरळीत डीबीटी वितरणासाठी हे बँक खाते आधार-सीडेड असल्याची खात्री करा.",
    "bankAccountNumberLabel": "बँक खाते क्रमांक",
    "confirmBankAccountNumberLabel": "बँक खाते क्रमांकाची पुष्टी करा",
    "ifscCodeLabel": "आयएफएससी कोड",
    "bankNameLabel": "बँकेचे नाव",
    "accountHolderNameLabel": "खातेदाराचे नाव",
    "mustMatchStudentName": "वर पडताळल्याप्रमाणे विद्यार्थ्याच्या नावाशी तंतोतंत जुळले पाहिजे",
    "saveAndContinueLabel": "जतन करा आणि सुरू ठेवा",
    "infoVerifiedUnderNationalTribal": "राष्ट्रीय आदिवासी डिजिटल फ्रेमवर्क अंतर्गत पडताळलेली माहिती • एनपीसीआय डीबीटी प्रोटोकॉलद्वारे संरक्षित बँक तपशील",
    "autoDetectedLabel": "स्वयंचलितपणे शोधले"
  };

  final keysTa = {
    "step2Of4ScholarVerification": "படி 2 இன் 4 • அறிஞர் சரிபார்ப்பு",
    "yourInformationTitle": "உங்கள் தகவல்",
    "completeYourInfoToContinue": "தொடர உங்கள் தகவலை முடிக்கவும்",
    "scholarProfileDetails": "அறிஞர் சுயவிவர விவரங்கள்",
    "preFilledOfficialScholarInfo": "டிஜிட்டல் பாஸ்போர்ட் மற்றும் டிஜிவால்ட்டிலிருந்து முன்பே நிரப்பப்பட்ட அதிகாரப்பூர்வ அறிஞர் தகவல்",
    "scholarNameLabel": "அறிஞர் பெயர்",
    "dobLabel": "பிறந்த தேதி",
    "genderLabel": "பாலினம்",
    "stTribeCommunityLabel": "எஸ்டி பழங்குடி சமூகம்",
    "stateDomicileLabel": "மாநில இருப்பிடம்",
    "priorQualificationLabel": "முந்தைய தகுதி",
    "qualifyingInstitutionLabel": "தகுதி பெறும் நிறுவனம்",
    "annualFamilyIncomeLabel": "ஆண்டு குடும்ப வருமானம்",
    "requiredInformationLabel": "தேவையான தகவல்",
    "fillRemainingDetails": "உதவித்தொகை செயலாக்கம் மற்றும் டிபிடி வங்கி பரிமாற்றத்திற்கு மீதமுள்ள விவரங்களை நிரப்பவும்",
    "mobileNumberLabel": "மொபைல் எண்",
    "emailAddressLabel": "மின்னஞ்சல் முகவரி",
    "currentAddressLabel": "தற்போதைய முகவரி",
    "courseYearOfStudyLabel": "படிப்பு / படிக்கும் ஆண்டு",
    "bankDbtDetailsLabel": "வங்கி & டிபிடி விவரங்கள் (நேரடி பலன் பரிமாற்றத்திற்கு)",
    "ensureAadhaarSeeded": "சுமூகமான டிபிடி விநியோகத்திற்கு இந்த வங்கி கணக்கு ஆதார் இணைக்கப்பட்டுள்ளதா என்பதை உறுதிப்படுத்தவும்.",
    "bankAccountNumberLabel": "வங்கி கணக்கு எண்",
    "confirmBankAccountNumberLabel": "வங்கி கணக்கு எண்ணை உறுதிப்படுத்தவும்",
    "ifscCodeLabel": "ஐஎஃப்எஸ்சி குறியீடு",
    "bankNameLabel": "வங்கியின் பெயர்",
    "accountHolderNameLabel": "கணக்கு வைத்திருப்பவரின் பெயர்",
    "mustMatchStudentName": "மேலே சரிபார்க்கப்பட்டபடி மாணவர் பெயருடன் சரியாக பொருந்த வேண்டும்",
    "saveAndContinueLabel": "சேமித்து தொடரவும்",
    "infoVerifiedUnderNationalTribal": "தேசிய பழங்குடியினர் டிஜிட்டல் கட்டமைப்பின் கீழ் சரிபார்க்கப்பட்ட தகவல் • எல்பிசிஐ டிபிடி நெறிமுறைகளால் பாதுகாக்கப்பட்ட வங்கி விவரங்கள்",
    "autoDetectedLabel": "தானாக கண்டறியப்பட்டது"
  };

  final keysTe = {
    "step2Of4ScholarVerification": "దశ 2 ఆఫ్ 4 • స్కాలర్ ధృవీకరణ",
    "yourInformationTitle": "మీ సమాచారం",
    "completeYourInfoToContinue": "కొనసాగించడానికి మీ సమాచారాన్ని పూర్తి చేయండి",
    "scholarProfileDetails": "స్కాలర్ ప్రొఫైల్ వివరాలు",
    "preFilledOfficialScholarInfo": "డిజిటల్ పాస్‌పోర్ట్ మరియు డిజివాల్ట్ నుండి ముందుగా నింపబడిన అధికారిక స్కాలర్ సమాచారం",
    "scholarNameLabel": "స్కాలర్ పేరు",
    "dobLabel": "పుట్టిన తేదీ",
    "genderLabel": "లింగం",
    "stTribeCommunityLabel": "ఎస్టీ తెగ సంఘం",
    "stateDomicileLabel": "రాష్ట్ర నివాసం",
    "priorQualificationLabel": "మునుపటి అర్హత",
    "qualifyingInstitutionLabel": "అర్హత సాధించిన సంస్థ",
    "annualFamilyIncomeLabel": "వార్షిక కుటుంబ ఆదాయం",
    "requiredInformationLabel": "అవసరమైన సమాచారం",
    "fillRemainingDetails": "స్కాలర్‌షిప్ ప్రాసెసింగ్ మరియు డీబీటీ బ్యాంక్ బదిలీ కోసం దయచేసి మిగిలిన వివరాలను పూరించండి",
    "mobileNumberLabel": "మొబైల్ నంబర్",
    "emailAddressLabel": "ఇమెయిల్ చిరునామా",
    "currentAddressLabel": "ప్రస్తుత చిరునామా",
    "courseYearOfStudyLabel": "కోర్సు / అధ్యయన సంవత్సరం",
    "bankDbtDetailsLabel": "బ్యాంక్ & డీబీటీ వివరాలు (డైరెక్ట్ బెనిఫిట్ ట్రాన్స్‌ఫర్ కోసం)",
    "ensureAadhaarSeeded": "సున్నితమైన డీబీటీ పంపిణీ కోసం ఈ బ్యాంక్ ఖాతా ఆధార్-సీడ్ చేయబడిందని నిర్ధారించుకోండి.",
    "bankAccountNumberLabel": "బ్యాంక్ ఖాతా సంఖ్య",
    "confirmBankAccountNumberLabel": "బ్యాంక్ ఖాతా సంఖ్యను నిర్ధారించండి",
    "ifscCodeLabel": "ఐఎఫ్ఎస్‌సి కోడ్",
    "bankNameLabel": "బ్యాంకు పేరు",
    "accountHolderNameLabel": "ఖాతాదారుని పేరు",
    "mustMatchStudentName": "పైన ధృవీకరించిన విధంగా విద్యార్థి పేరు సరిగ్గా సరిపోలాలి",
    "saveAndContinueLabel": "సేవ్ చేసి కొనసాగించండి",
    "infoVerifiedUnderNationalTribal": "నేషనల్ ట్రైబల్ డిజిటల్ ఫ్రేమ్‌వర్క్ కింద ధృవీకరించబడిన సమాచారం • ఎన్‌పిసిఐ డీబీటీ ప్రోటోకాల్‌ల ద్వారా రక్షించబడిన బ్యాంక్ వివరాలు",
    "autoDetectedLabel": "స్వయంచాలకంగా కనుగొనబడింది"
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
