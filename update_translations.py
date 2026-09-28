import json

translations = {
    'en': {
        'keyEligibility': 'Key Eligibility',
        'education': 'Education',
        'postMatricHigherEd': 'Post-Matric / Higher Education',
        'familyIncome': 'Family Income',
        'withinRequiredLimit': 'Within required limit',
        'stStatus': 'ST Status',
        'statusVerified': 'Verified',
        'institution': 'Institution',
        'eligible': 'Eligible',
        'applicationDeadline': 'Application Deadline',
        'october31': '31 October 2024',
        'startApplication': 'Start Application'
    },
    'hi': {
        'keyEligibility': 'मुख्य पात्रता',
        'education': 'शिक्षा',
        'postMatricHigherEd': 'पोस्ट-मैट्रिक / उच्च शिक्षा',
        'familyIncome': 'पारिवारिक आय',
        'withinRequiredLimit': 'आवश्यक सीमा के भीतर',
        'stStatus': 'ST स्थिति',
        'statusVerified': 'सत्यापित',
        'institution': 'संस्थान',
        'eligible': 'योग्य',
        'applicationDeadline': 'आवेदन की अंतिम तिथि',
        'october31': '31 अक्टूबर 2024',
        'startApplication': 'आवेदन शुरू करें'
    },
    'mr': {
        'keyEligibility': 'मुख्य पात्रता',
        'education': 'शिक्षण',
        'postMatricHigherEd': 'पोस्ट-मॅट्रिक / उच्च शिक्षण',
        'familyIncome': 'कौटुंबिक उत्पन्न',
        'withinRequiredLimit': 'आवश्यक मर्यादेत',
        'stStatus': 'ST स्थिती',
        'statusVerified': 'पडताळणी झाली',
        'institution': 'संस्था',
        'eligible': 'पात्र',
        'applicationDeadline': 'अर्जाची अंतिम मुदत',
        'october31': '31 ऑक्टोबर 2024',
        'startApplication': 'अर्ज सुरू करा'
    },
    'te': {
        'keyEligibility': 'ముఖ్య అర్హత',
        'education': 'విద్య',
        'postMatricHigherEd': 'పోస్ట్-మెట్రిక్ / ఉన్నత విద్య',
        'familyIncome': 'కుటుంబ ఆదాయం',
        'withinRequiredLimit': 'అవసరమైన పరిమితిలో',
        'stStatus': 'ST స్థితి',
        'statusVerified': 'ధృవీకరించబడింది',
        'institution': 'సంస్థ',
        'eligible': 'అర్హత ఉంది',
        'applicationDeadline': 'దరఖాస్తు గడువు',
        'october31': '31 అక్టోబర్ 2024',
        'startApplication': 'దరఖాస్తు ప్రారంభించండి'
    },
    'ta': {
        'keyEligibility': 'முக்கிய தகுதி',
        'education': 'கல்வி',
        'postMatricHigherEd': 'போஸ்ட்-மெட்ரிக் / உயர்கல்வி',
        'familyIncome': 'குடும்ப வருமானம்',
        'withinRequiredLimit': 'தேவையான வரம்பிற்குள்',
        'stStatus': 'ST நிலை',
        'statusVerified': 'சரிபார்க்கப்பட்டது',
        'institution': 'நிறுவனம்',
        'eligible': 'தகுதியுடையது',
        'applicationDeadline': 'விண்ணப்ப கடைசி தேதி',
        'october31': '31 அக்டோபர் 2024',
        'startApplication': 'விண்ணப்பத்தை தொடங்கவும்'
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
