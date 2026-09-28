import json

translations = {
    'hi': {
        'chooseScholarship': 'छात्रवृत्ति चुनें',
        'selectScholarshipScheme': 'जारी रखने के लिए एक छात्रवृत्ति योजना चुनें',
        'forClass9And10': 'कक्षा 9 और 10 के छात्रों के लिए',
        'forClass11And12': 'कक्षा 11, 12, डिग्री और डिप्लोमा के लिए',
        'forPremierInstitutes': 'प्रमुख संस्थानों (IITs, NITs, IIMs) के लिए',
        'forMphilPhd': 'M.Phil और Ph.D. विद्वानों के लिए',
        'forPostgradAbroad': 'विदेश में स्नातकोत्तर अध्ययन के लिए',
        'applicationsTitle': 'आवेदन',
        'trackManageScholarships': 'अपनी छात्रवृत्ति ट्रैक और प्रबंधित करें',
        'newApplication': 'नया आवेदन',
        'startApplyingForNew': 'नई छात्रवृत्ति योजना के लिए आवेदन करना शुरू करें',
        'myApplications': 'मेरे आवेदन',
        'activeCount': '2 सक्रिय',
        'updatedToday': 'आज अपडेट किया गया',
        'postMatricScholar': 'पोस्ट-मैट्रिक स्कॉलर',
        'ay202425MotaScheme': 'AY 2024–25 • MoTA योजना',
        'stepSubmitted': 'जमा किया गया',
        'stepVerification': 'सत्यापन',
        'stepSanction': 'मंजूरी',
        'stepPayment': 'भुगतान',
        'applicationId': 'आवेदन आईडी',
        'submittedOn': 'जमा करने की तिथि',
        'viewApplicationDetails': 'आवेदन विवरण देखें',
        'ay202425HigherEd': 'AY 2024–25 • उच्च शिक्षा',
        'draft': 'ड्राफ्ट',
        'pausedAtStep3': 'चरण 3/4 पर रुका: पाठ्यक्रम विवरण',
        'infoSavedSafely': 'आपकी दर्ज की गई जानकारी सुरक्षित रूप से सहेजी गई है।',
        'continueApplication': 'आवेदन जारी रखें'
    },
    'mr': {
        'chooseScholarship': 'शिष्यवृत्ती निवडा',
        'selectScholarshipScheme': 'पुढे चालू ठेवण्यासाठी शिष्यवृत्ती योजना निवडा',
        'forClass9And10': 'इयत्ता 9 वी आणि 10 वी च्या विद्यार्थ्यांसाठी',
        'forClass11And12': 'इयत्ता 11, 12, पदवी आणि पदविका साठी',
        'forPremierInstitutes': 'प्रमुख संस्थांसाठी (IITs, NITs, IIMs)',
        'forMphilPhd': 'M.Phil आणि Ph.D. अभ्यासकांसाठी',
        'forPostgradAbroad': 'परदेशातील पदव्युत्तर शिक्षणासाठी',
        'applicationsTitle': 'अर्ज',
        'trackManageScholarships': 'तुमच्या शिष्यवृत्तीचा मागोवा घ्या आणि व्यवस्थापित करा',
        'newApplication': 'नवीन अर्ज',
        'startApplyingForNew': 'नवीन शिष्यवृत्ती योजनेसाठी अर्ज करणे सुरू करा',
        'myApplications': 'माझे अर्ज',
        'activeCount': '2 सक्रिय',
        'updatedToday': 'आज अद्यतनित',
        'postMatricScholar': 'पोस्ट-मॅट्रिक अभ्यासक',
        'ay202425MotaScheme': 'AY 2024–25 • MoTA योजना',
        'stepSubmitted': 'सादर केले',
        'stepVerification': 'पडताळणी',
        'stepSanction': 'मंजुरी',
        'stepPayment': 'पैसे भरणे',
        'applicationId': 'अर्ज आयडी',
        'submittedOn': 'रोजी सादर केले',
        'viewApplicationDetails': 'अर्जाचे तपशील पहा',
        'ay202425HigherEd': 'AY 2024–25 • उच्च शिक्षण',
        'draft': 'मसुदा',
        'pausedAtStep3': 'चरण 3 पैकी 4 वर थांबवले: अभ्यासक्रमाचा तपशील',
        'infoSavedSafely': 'तुम्ही प्रविष्ट केलेली माहिती सुरक्षितपणे जतन केली आहे.',
        'continueApplication': 'अर्ज चालू ठेवा'
    },
    'te': {
        'chooseScholarship': 'స్కాలర్‌షిప్‌ని ఎంచుకోండి',
        'selectScholarshipScheme': 'కొనసాగించడానికి స్కాలర్‌షిప్ పథకాన్ని ఎంచుకోండి',
        'forClass9And10': '9 మరియు 10 వ తరగతి విద్యార్థుల కోసం',
        'forClass11And12': '11, 12, డిగ్రీ మరియు డిప్లొమా కోసం',
        'forPremierInstitutes': 'ప్రీమియర్ ఇన్‌స్టిట్యూట్‌ల కోసం (IITs, NITs, IIMs)',
        'forMphilPhd': 'M.Phil మరియు Ph.D. పండితుల కోసం',
        'forPostgradAbroad': 'విదేశాలలో పోస్ట్ గ్రాడ్యుయేట్ అధ్యయనాల కోసం',
        'applicationsTitle': 'దరఖాస్తులు',
        'trackManageScholarships': 'మీ స్కాలర్‌షిప్‌లను ట్రాక్ చేయండి మరియు నిర్వహించండి',
        'newApplication': 'కొత్త దరఖాస్తు',
        'startApplyingForNew': 'కొత్త స్కాలర్‌షిప్ పథకం కోసం దరఖాస్తు చేయడం ప్రారంభించండి',
        'myApplications': 'నా దరఖాస్తులు',
        'activeCount': '2 యాక్టివ్',
        'updatedToday': 'ఈరోజు నవీకరించబడింది',
        'postMatricScholar': 'పోస్ట్-మెట్రిక్ స్కాలర్',
        'ay202425MotaScheme': 'AY 2024–25 • MoTA పథకం',
        'stepSubmitted': 'సమర్పించబడింది',
        'stepVerification': 'ధృవీకరణ',
        'stepSanction': 'మంజూరు',
        'stepPayment': 'చెల్లింపు',
        'applicationId': 'దరఖాస్తు ID',
        'submittedOn': 'సమర్పించిన తేదీ',
        'viewApplicationDetails': 'దరఖాస్తు వివరాలను వీక్షించండి',
        'ay202425HigherEd': 'AY 2024–25 • ఉన్నత విద్య',
        'draft': 'డ్రాఫ్ట్',
        'pausedAtStep3': 'దశ 3లో పాజ్ చేయబడింది: కోర్సు వివరాలు',
        'infoSavedSafely': 'మీరు నమోదు చేసిన సమాచారం సురక్షితంగా సేవ్ చేయబడింది.',
        'continueApplication': 'దరఖాస్తు కొనసాగించండి'
    },
    'ta': {
        'chooseScholarship': 'உதவித்தொகையைத் தேர்ந்தெடுக்கவும்',
        'selectScholarshipScheme': 'தொடர ஒரு உதவித்தொகை திட்டத்தை தேர்வு செய்யவும்',
        'forClass9And10': '9 மற்றும் 10 ஆம் வகுப்பு மாணவர்களுக்கு',
        'forClass11And12': 'வகுப்பு 11, 12, பட்டம் மற்றும் டிப்ளமோ',
        'forPremierInstitutes': 'பிரீமியர் கல்வி நிறுவனங்களுக்கு (IITs, NITs, IIMs)',
        'forMphilPhd': 'M.Phil மற்றும் Ph.D. மாணவர்களுக்கு',
        'forPostgradAbroad': 'வெளிநாட்டில் முதுகலை படிப்புக்கு',
        'applicationsTitle': 'விண்ணப்பங்கள்',
        'trackManageScholarships': 'உங்கள் உதவித்தொகைகளைக் கண்காணிக்கவும் மற்றும் நிர்வகிக்கவும்',
        'newApplication': 'புதிய விண்ணப்பம்',
        'startApplyingForNew': 'புதிய உதவித்தொகை திட்டத்திற்கு விண்ணப்பிக்க தொடங்கவும்',
        'myApplications': 'என் விண்ணப்பங்கள்',
        'activeCount': '2 செயலில் உள்ளது',
        'updatedToday': 'இன்று புதுப்பிக்கப்பட்டது',
        'postMatricScholar': 'போஸ்ட்-மெட்ரிக் அறிஞர்',
        'ay202425MotaScheme': 'AY 2024–25 • MoTA திட்டம்',
        'stepSubmitted': 'சமர்ப்பிக்கப்பட்டது',
        'stepVerification': 'சரிபார்ப்பு',
        'stepSanction': 'ஒப்புதல்',
        'stepPayment': 'பணம் செலுத்துதல்',
        'applicationId': 'விண்ணப்ப ஐடி',
        'submittedOn': 'சமர்ப்பிக்கப்பட்ட தேதி',
        'viewApplicationDetails': 'விண்ணப்ப விவரங்களைக் காண்க',
        'ay202425HigherEd': 'AY 2024–25 • உயர்கல்வி',
        'draft': 'வரைவு',
        'pausedAtStep3': 'படி 3 இல் இடைநிறுத்தப்பட்டது: பாட விவரங்கள்',
        'infoSavedSafely': 'நீங்கள் உள்ளிட்ட தகவல் பாதுகாப்பாக சேமிக்கப்பட்டுள்ளது.',
        'continueApplication': 'விண்ணப்பத்தை தொடரவும்'
    }
}

for lang, data_dict in translations.items():
    file_path = f"c:/SIH-App/l10n/app_{lang}.arb"
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = json.load(f)
        
        for k, v in data_dict.items():
            content[k] = v
            
        with open(file_path, 'w', encoding='utf-8') as f:
            json.dump(content, f, indent=2, ensure_ascii=False)
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
