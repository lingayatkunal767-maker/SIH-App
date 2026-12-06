import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sih_app/core/constants/api_constants.dart';
import 'package:sih_app/features/jago/models/chat_message.dart';
import 'package:sih_app/features/jago/repositories/jago_repository.dart';
import 'package:sih_app/features/jago/utils/jago_localization.dart';

class JagoAIService {
  final JagoRepository _repository;

  JagoAIService({JagoRepository? repository})
      : _repository = repository ?? JagoRepository();

  /// Hybrid message response generator with live Supabase database grounding
  Future<ChatMessage> getResponse({
    required String query,
    required String languageCode,
    VoidCallback? onReviewIncomeAction,
    VoidCallback? onViewApplicationAction,
  }) async {
    final cleanQuery = query.toLowerCase().trim();
    final lang = languageCode.toUpperCase();
    String intent = 'GENERAL';
    ChatMessage response;

    // 1. Check for live application status queries
    if (_matchesPattern(cleanQuery, [
      'status',
      'track',
      'application status',
      'post-matric',
      'scholarship status',
      'where is my',
      'verification',
      'स्थिति',
      'अर्ज',
      'पडताळणी',
      'దరఖాస్తు',
      'పరిశీలన',
      'நிலை',
      'சரிபார்ப்பு',
    ])) {
      intent = 'APPLICATION_STATUS';
      response = await _generateStatusResponse(
        lang: lang,
        onReviewIncome: onReviewIncomeAction,
      );
    } else if (_matchesPattern(cleanQuery, [
      'eligibility',
      'eligible',
      'can i apply',
      'criteria',
      'qualify',
      'income limit',
      'scheme',
      'पात्रता',
      'पात्र',
      'అర్హత',
      'స్కాలర్‌షిప్',
      'தகுதி',
      'உதவித்தொகை',
    ])) {
      intent = 'ELIGIBILITY_CHECK';
      response = await _generateEligibilityResponse(lang: lang);
    } else if (_matchesPattern(cleanQuery, [
      'document',
      'documents',
      'certificate',
      'what to upload',
      'required',
      'papers',
      'digilocker',
      'digivault',
      'दस्तावेज',
      'कागदपत्रे',
      'పత్రాలు',
      'ధృవీకరణ',
      'ஆவணங்கள்',
      'சான்றிதழ்',
    ])) {
      intent = 'DOCUMENTS_REQUIRED';
      response = _generateDocumentsResponse(lang: lang);
    } else if (_matchesPattern(cleanQuery, [
      'dbt',
      'payment',
      'disbursement',
      'money',
      'bank',
      'aadhaar seed',
      'npci',
      'pfms',
      'account',
      'भुगतान',
      'पैसे',
      'पेमेंट',
      'ఖాతా',
      'చెల్లింపు',
      'பணம்',
      'கணக்கு',
    ])) {
      intent = 'DBT_PAYMENT_STATUS';
      response = await _generateDbtResponse(lang: lang);
    } else if (_matchesPattern(cleanQuery, [
      'income certificate',
      'renew income',
      'fy 24-25',
      'tahsildar',
      'update income',
      'आय प्रमाण',
      'उत्पन्न',
      'ఆదాయ',
      'வருமானம்',
    ])) {
      intent = 'DEFICIENCY_RESOLUTION';
      response = _generateIncomeRenewalResponse(lang: lang);
    } else {
      // 5. Query Supabase jago_knowledge (RAG Fallback)
      final ragResponse = await _repository.queryJagoKnowledge(query, lang);
      if (ragResponse != null && ragResponse.isNotEmpty) {
        intent = 'KNOWLEDGE_BASE_RAG';
        response = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: ragResponse,
          isUser: false,
          timestamp: DateTime.now(),
          suggestionChips: [
            JagoStrings.get('checkStatus', lang),
            JagoStrings.get('documentsRequired', lang),
          ],
        );
      } else if (ApiConstants.geminiApiKey.isNotEmpty) {
        ChatMessage? geminiMsg;
        try {
          final geminiReply = await _callGeminiApi(query, lang);
          if (geminiReply != null && geminiReply.isNotEmpty) {
            intent = 'GEMINI_AI_REPLY';
            geminiMsg = ChatMessage(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              text: geminiReply,
              isUser: false,
              timestamp: DateTime.now(),
              suggestionChips: [
                JagoStrings.get('checkStatus', lang),
                JagoStrings.get('documentsRequired', lang),
                JagoStrings.get('dbtStatus', lang),
                JagoStrings.get('checkEligibility', lang),
              ],
            );
          }
        } catch (e) {
          debugPrint('Gemini API call error: $e. Falling back to MoTA domain engine.');
        }
        response = geminiMsg ?? _generateDefaultMoTAResponse(query, lang: lang);
      } else {
        intent = 'GENERAL_MOTA_QUERY';
        response = _generateDefaultMoTAResponse(query, lang: lang);
      }
    }

    // Persist conversation to Supabase jago_chat_history in the background
    _repository.logChatMessage(
      query: query,
      response: response.text,
      intent: intent,
      languageCode: lang,
    );

    return response;
  }

  bool _matchesPattern(String text, List<String> keywords) {
    return keywords.any((k) => text.contains(k));
  }

  Future<ChatMessage> _generateStatusResponse({
    required String lang,
    VoidCallback? onReviewIncome,
  }) async {
    final app = await _repository.getActiveApplication();
    final appId = app['applicationId'] ?? 'MOTA-2024-88492';
    final scheme = app['schemeName'] ?? 'Post-Matric Scholarship for ST Students';
    final status = (app['status'] as String? ?? 'UNDER VERIFICATION').toUpperCase();
    final isSanctioned = status == 'SANCTIONED';
    final isDisbursed = status == 'DISBURSED';
    final isApproved = status == 'APPROVED';
    final isCompletedOrCleared = isSanctioned || isDisbursed || isApproved;
    final hasDeficiency = app['incomeDeficiency'] == true && !isCompletedOrCleared;
    final amount = app['disbursementAmount'] ?? '₹15,000';
    final bank = app['bankName'] ?? 'Bank of India';
    final utr = app['utrNumber'];

    final items = <JagoStatusItem>[
      JagoStatusItem(
        icon: Icons.badge_outlined,
        title: JagoStrings.get('stCertificate', lang),
        badgeText: JagoStrings.get('verifiedDigiVault', lang),
        badgeIcon: Icons.check_circle_outline,
      ),
    ];

    final docType = app['deficiencyDocType'] as String? ?? 'Income Certificate';

    if (hasDeficiency) {
      items.add(
        JagoStatusItem(
          icon: Icons.warning_amber_rounded,
          iconColor: const Color(0xFFE65100),
          title: docType,
          subtitle: app['deficiencyReason'] ?? 'Action required on uploaded document',
          subtitleColor: const Color(0xFFE65100),
        ),
      );
    } else {
      items.add(
        JagoStatusItem(
          icon: Icons.check_circle_outline,
          iconColor: const Color(0xFF2E7D32),
          title: isCompletedOrCleared ? 'All Documents Verified' : 'Income & Academic Records',
          badgeText: JagoStrings.get('verifiedDigiVault', lang),
          badgeIcon: Icons.check_circle_outline,
        ),
      );
    }

    items.add(
      JagoStatusItem(
        icon: Icons.account_balance_outlined,
        title: JagoStrings.get('dbtAccount', lang),
        badgeText: isDisbursed 
            ? 'Funds Disbursed' 
            : (isSanctioned ? 'DBT Mandate Queued' : JagoStrings.get('aadhaarSeeded', lang)),
        badgeIcon: Icons.check_circle_outline,
      ),
    );

    final card = JagoStatusCard(
      schemeName: '$scheme (${app['academicYear']})',
      status: status,
      statusSubtitle: '${app['verifyingOfficer']}',
      items: items,
      actionButtonText: hasDeficiency
          ? 'Review $docType'
          : (isSanctioned ? 'View Sanction Details' : 'View Application $appId'),
      actionButtonIcon: hasDeficiency 
          ? Icons.upload_file_outlined 
          : (isSanctioned ? Icons.verified_outlined : Icons.description_outlined),
      onAction: onReviewIncome,
    );

    String statusText;
    List<String> chips;

    if (isDisbursed) {
      statusText = "🎉 Excellent news! Your scholarship application $appId for $scheme has been successfully DISBURSED ($amount).\n\n• Bank: $bank\n${utr != null ? '• UTR Reference: $utr\n' : ''}• Mode: PFMS Direct Benefit Transfer (DBT)";
      chips = ['Download Receipt', 'Check DBT Status', 'Next Academic Year Renewal'];
    } else if (isSanctioned) {
      statusText = "✅ Congratulations! Your application $appId for $scheme has been SANCTIONED for $amount by the Ministry of Tribal Affairs.\n\n• Current Stage: Stage 4 (PFMS Payment Gateway Release)\n• DBT Account: $bank\n• Estimated Release: Within 3-5 working days.";
      chips = ['Check DBT Status', 'Download Sanction Order', 'Contact DTWO'];
    } else if (hasDeficiency) {
      final defReason = app['deficiencyReason'] ?? 'Discrepancy noted by Welfare Officer';
      final defAction = app['deficiencyAction'] ?? 'Please upload a valid certificate via DigiVault';
      if (lang == 'HI') {
        statusText = "आपका छात्रवृत्ति आवेदन $appId ($scheme) वर्तमान में सत्यापनाधीन है।\n\n⚠️ आवश्यक कार्रवाई ($docType): $defReason। $defAction";
      } else if (lang == 'MR') {
        statusText = "तुमचा अर्ज $appId ($scheme) सध्या पडताळणी अंतर्गत आहे.\n\n⚠️ महत्त्वाची कृती ($docType): $defReason. $defAction";
      } else {
        statusText = "Your scholarship application $appId ($scheme) is currently UNDER VERIFICATION.\n\n⚠️ Action Required on $docType: $defReason.\n💡 $defAction to prevent payment delays.";
      }
      chips = ['How to update $docType?', 'When will DTWO verify?', 'Check DBT bank seeding'];
    } else {
      statusText = "Your application $appId ($scheme) is active in Stage ${app['currentStage']}: UNDER VERIFICATION by ${app['verifyingOfficer']}.\n\n• Health Score: ${app['healthScore']}%\n• Verified Documents: All caste & income certificates verified via DigiVault\n• DBT Account: $bank (NPCI Active)";
      chips = ['When will DTWO verify?', 'Check DBT bank seeding', 'View All Documents'];
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: statusText,
      isUser: false,
      timestamp: DateTime.now(),
      statusCard: card,
      suggestionChips: chips,
    );
  }

  Future<ChatMessage> _generateEligibilityResponse({required String lang}) async {
    final profile = await _repository.getStudentProfile();

    String text;
    List<String> chips;

    if (lang == 'HI') {
      text =
          "आपकी प्रोफ़ाइल (${profile['category']}, वार्षिक पारिवारिक आय: ${profile['familyIncome']}) के अनुसार MoTA जनजातीय छात्रवृत्ति पात्रता:\n\n"
          "1. पोस्ट-मैट्रिक एसटी छात्रवृत्ति: ✅ पूर्णतः पात्र (वार्षिक आय सीमा: ₹2.50 लाख)\n"
          "   - लाभ: पूर्ण ट्यूशन फीस प्रतिपूर्ति + ₹1,200/माह तक मासिक निर्वाह भत्ता।\n"
          "2. टॉप क्लास एजुकेशन योजना (IIT, NIT, IIM): ✅ पात्र (आय सीमा: ₹6.00 लाख)\n"
          "3. नेशनल ओवरसीज स्कॉलरशिप (विदेश अध्ययन): ✅ पात्र (आय सीमा: ₹6.00 लाख)\n\n"
          "💡 सलाह: आपका आधार बैंक खाते से एनपीसीआई (NPCI) मैप है, इसलिए राशि सीधे आपके बैंक में आएगी।";
      chips = ['पोस्ट-मैट्रिक के लिए आवेदन करें', 'आवश्यक दस्तावेज़', 'आवेदन की स्थिति जांचें'];
    } else if (lang == 'MR') {
      text =
          "तुमच्या प्रोफाइलनुसार (${profile['category']}, कौटुंबिक उत्पन्न: ${profile['familyIncome']}) MoTA शिष्यवृत्ती पात्रता:\n\n"
          "1. पोस्ट-मॅट्रिक एसटी शिष्यवृत्ती: ✅ पूर्णपणे पात्र (उत्पन्न मर्यादा: ₹२.५० लाख)\n"
          "   - लाभ: पूर्ण शिक्षण शुल्क + दरमहा ₹१,२०० पर्यंत निर्वाह भत्ता.\n"
          "2. टॉप क्लास एज्युकेशन योजना (IIT/NIT/AIIMS): ✅ पात्र (उत्पन्न मर्यादा: ₹६.०० लाख)\n"
          "3. राष्ट्रीय परदेशी शिष्यवृत्ती: ✅ पात्र (उत्पन्न मर्यादा: ₹६.०० लाख)\n\n"
          "💡 टीप: तुमचे आधार बँक खात्याशी जोडलेले असल्याने रक्कम थेट DBT द्वारे जमा होईल.";
      chips = ['पोस्ट-मॅट्रिक अर्ज करा', 'आवश्यक कागदपत्रे', 'अर्ज स्थिती तपासा'];
    } else if (lang == 'TE') {
      text =
          "మీ ప్రొఫైల్ (${profile['category']}, కుటుంబ ఆదాయం: ${profile['familyIncome']}) ప్రకారం MoTA స్కాలర్‌షిప్ అర్హత వివరాలు:\n\n"
          "1. పోస్ట్-మెట్రిక్ ఎస్టీ స్కాలర్‌షిప్: ✅ పూర్తి అర్హత (ఆదాయ పరిమితి: ₹2.50 లక్షలు)\n"
          "   - ప్రయోజనాలు: పూర్తి ట్యూషన్ ఫీజు రీయింబర్స్‌మెంట్ + నెలకు ₹1,200 వరకు భత్యం.\n"
          "2. టాప్ క్లాస్ ఎడ్యుకేషన్ స్కీమ్ (IIT, NIT, IIM): ✅ అర్హులు (పరిమితి: ₹6.00 లక్షలు)\n"
          "3. నేషనల్ ఓవర్సీస్ స్కాలర్‌షిప్ (విదేశీ విద్య): ✅ అర్హులు (పరిమితి: ₹6.00 లక్షలు)\n\n"
          "💡 సూచన: మీ బ్యాంక్ ఖాతా ఆధార్‌తో అనుసంధానించబడి ఉన్నందున DBT ద్వారా నగదు జమ అవుతుంది.";
      chips = ['పోస్ట్-మెట్రిక్ దరఖాస్తు', 'అవసరమైన పత్రాలు', 'దరఖాస్తు స్థితి'];
    } else if (lang == 'TA') {
      text =
          "உங்கள் சுயவிவரத்தின்படி (${profile['category']}, குடும்ப வருமானம்: ${profile['familyIncome']}) MoTA கல்வி உதவித்தொகை தகுதி:\n\n"
          "1. போஸ்ட்-மெட்ரிக் எஸ்டி உதவித்தொகை: ✅ முழு தகுதி (வருமான வரம்பு: ₹2.50 லட்சம்)\n"
          "   - பயன்கள்: முழுக் கல்வி கட்டண விலக்கு + மாதம் ₹1,200 வரை பராமரிப்பு படி.\n"
          "2. டாப் கிளாஸ் கல்வித் திட்டம் (IIT, NIT, IIM): ✅ தகுதி (வருமான வரம்பு: ₹6.00 லட்சம்)\n"
          "3. தேசிய வெளிநாட்டு கல்வி உதவித்தொகை: ✅ தகுதி (வருமான வரம்பு: ₹6.00 லட்சம்)\n\n"
          "💡 குறிப்பு: உங்கள் வங்கிக் கணக்கு ஆதாருடன் இணைக்கப்பட்டுள்ளதால் பணம் நேரடியாக DBT மூலம் வரும்.";
      chips = ['போஸ்ட்-மெட்ரிக் விண்ணப்பி', 'தேவையான ஆவணங்கள்', 'விண்ணப்ப நிலை'];
    } else {
      text =
          "Based on your profile (${profile['category']}, Family Income: ${profile['familyIncome']}), here is your MoTA Scholarship eligibility:\n\n"
          "1. Post-Matric ST Scholarship: ✅ Fully Eligible (Cap: ₹2.50 Lakh/yr)\n"
          "   - Benefits: 100% compulsory fees reimbursement + monthly allowance up to ₹1,200/mo.\n"
          "2. Top Class Education Scheme (IITs, NITs, IIMs): ✅ Eligible (Cap: ₹6.00 Lakh/yr)\n"
          "3. National Overseas Scholarship: ✅ Eligible (Cap: ₹6.00 Lakh/yr)\n\n"
          "💡 Tip: As an ST candidate enrolled in Diploma/Degree, you receive direct PFMS DBT disbursement.";
      chips = [
        'Apply for Post-Matric',
        'Top Class Education Scheme',
        'Check Application Status',
      ];
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      suggestionChips: chips,
    );
  }

  ChatMessage _generateDocumentsResponse({required String lang}) {
    String text;
    List<String> chips;

    if (lang == 'HI') {
      text =
          "📋 जनजातीय कार्य मंत्रालय (MoTA) छात्रवृत्ति हेतु अनिवार्य दस्तावेज़:\n\n"
          "1. एसटी जाति प्रमाण पत्र: उप-विभागीय अधिकारी (SDO) द्वारा जारी या डिजिलॉकर / डिजिवॉल्ट से तुरंत प्राप्त।\n"
          "2. चालू वित्त वर्ष का आय प्रमाण पत्र: तहसीलदार / सक्षम राजस्व अधिकारी द्वारा जारी (पारिवारिक आय ≤ ₹2.50 लाख)।\n"
          "3. आधार कार्ड: बैंक खाते से एनपीसीआई (NPCI DBT) एक्टिव लिंक्ड।\n"
          "4. पिछले वर्ष की अंकसूची (Marksheet).\n"
          "5. कॉलेज बोनाफाइड एवं शुल्क रसीद (College Bonafide & Fee Receipt).\n"
          "6. छात्र का सक्रिय बैंक खाता पासबुक।";
      chips = ['डिजिलॉकर से जोड़ें', 'आय प्रमाण पत्र प्रारूप', 'डीबीटी स्थिति देखें'];
    } else if (lang == 'MR') {
      text =
          "📋 MoTA आदिवासी शिष्यवृत्तीसाठी आवश्यक अनिवार्य कागदपत्रे:\n\n"
          "1. एसटी जात प्रमाणपत्र: उपविभागीय अधिकारी (SDO) द्वारे दिलेले किंवा DigiLocker / DigiVault द्वारे त्वरित पडताळलेले.\n"
          "2. चालू वर्षाचे उत्पन्न प्रमाणपत्र: तहसीलदार / सक्षम प्राधिकरणाचे (उत्पन्न मर्यादा ≤ ₹२.५० लाख).\n"
          "3. आधार कार्ड: बँक खात्याशी NPCI DBT जोडलेले असणे आवश्यक.\n"
          "4. मागील वर्षाची गुणपत्रिका (Marksheet).\n"
          "5. कॉलेज बोनाफाईड प्रमाणपत्र व फी पावती.\n"
          "6. विद्यार्थ्याचे सक्रिय बँक पासबुक.";
      chips = ['DigiLocker सह सिंक करा', 'उत्पन्न प्रमाणपत्र माहिती', 'डीबीटी तपासा'];
    } else if (lang == 'TE') {
      text =
          "📋 MoTA ఎస్టీ స్కాలర్‌షిప్‌లకు అవసరమైన ముఖ్యమైన పత్రాలు:\n\n"
          "1. ఎస్టీ కుల ధృవీకరణ పత్రం: డిజిలాకర్ లేదా రెవెన్యూ అధికారి జారీ చేసినది.\n"
          "2. ప్రస్తుత ఆర్థిక సంవత్సర ఆదాయ ధృవీకరణ పత్రం (కుటుంబ ఆదాయం ≤ ₹2.50 లక్షలు).\n"
          "3. ఆధార్ కార్డు: బ్యాంక్ ఖాతాతో NPCI DBT అనుసంధానమై ఉండాలి.\n"
          "4. మునుపటి సంవత్సరం మార్కుల జాబితా (Marksheet).\n"
          "5. కళాశాల బోనఫైడ్ సర్టిఫికెట్ మరియు ఫీజు రశీదు.\n"
          "6. విద్యార్థి క్రియాశీల బ్యాంక్ పాస్‌బుక్.";
      chips = ['డిజిలాకర్ కనెక్ట్ చేయండి', 'ఆదాయ ధృవీకరణ పత్రం', 'DBT స్థితి'];
    } else if (lang == 'TA') {
      text =
          "📋 MoTA எஸ்டி கல்வி உதவித்தொகைக்கான கட்டாய ஆவணங்கள்:\n\n"
          "1. எஸ்டி சாதிச் சான்றிதழ்: டிஜிலாக்கர் அல்லது வருவாய்த் துறையால் வழங்கப்பட்டது.\n"
          "2. நடப்பு நிதியாண்டு வருமானச் சான்றிதழ் (வருமானம் ≤ ₹2.50 லட்சம்).\n"
          "3. ஆதார் அட்டை: வங்கியுடன் NPCI DBT இணைக்கப்பட்டிருக்க வேண்டும்.\n"
          "4. முந்தைய ஆண்டின் மதிப்பெண் பட்டியல் (Marksheet).\n"
          "5. கல்லூரி போனஃபைட் சான்றிதழ் மற்றும் கட்டண ரசீது.\n"
          "6. மாணவர் வங்கிக் கணக்கு புத்தகம்.";
      chips = ['டிஜிலாக்கர் இணைப்பு', 'வருமானச் சான்றிதழ்', 'DBT நிலை சரிபார்'];
    } else {
      text =
          "📋 Mandatory Documents for MoTA ST Scholarships:\n\n"
          "1. ST Caste Certificate: Issued by SDO or fetched instantly via DigiLocker / DigiVault.\n"
          "2. Current Income Certificate: Issued by Tahsildar for FY 2024–25 (Family income ≤ ₹2.50 Lakh).\n"
          "3. Aadhaar Card: Must be linked with bank for DBT (NPCI mapped).\n"
          "4. Previous Year Marksheet: DigiLocker verified or signed.\n"
          "5. College Bonafide & Fee Receipt: Issued by your polytechnic/college.\n"
          "6. Student Bank Passbook: Active saving account.";
      chips = [
        'Fetch from DigiLocker',
        'Check Aadhaar Bank Link',
        'Check Application Status',
      ];
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      suggestionChips: chips,
    );
  }

  Future<ChatMessage> _generateDbtResponse({required String lang}) async {
    final app = await _repository.getActiveApplication();

    String text;
    List<String> chips;

    if (lang == 'HI') {
      text =
          "💳 आवेदन संख्या ${app['applicationId']} हेतु डीबीटी और भुगतान विवरण:\n\n"
          "• आधार-बैंक सीडिंग: ✅ सक्रिय एवं एनपीसीआई (NPCI) मैप\n"
          "• बैंक खाता: ${app['bankName']}\n"
          "• स्वीकृत राशि: ${app['disbursementAmount']}\n"
          "• भुगतान माध्यम: PFMS डायरेक्ट बेनिफिट ट्रांसफर (DBT)\n\n"
          "📌 सूचना: जिला जनजातीय कल्याण अधिकारी द्वारा आपके आय प्रमाण पत्र सत्यापन के 5-7 कार्य दिवसों के भीतर राशि आपके बैंक खाते में जमा कर दी जाएगी।";
      chips = ['आवेदन की स्थिति जांचें', 'एनपीसीआई आधार पोर्टल', 'अधिकारी से संपर्क करें'];
    } else if (lang == 'MR') {
      text =
          "💳 अर्ज क्रमांक ${app['applicationId']} साठी डीबीटी व पेमेंट माहिती:\n\n"
          "• आधार-बँक जोडणी: ✅ सक्रिय व NPCI मॅप आहे\n"
          "• बँक खाते: ${app['bankName']}\n"
          "• मंजूर रक्कम: ${app['disbursementAmount']}\n"
          "• पेमेंट गेटवे: PFMS थेट लाभ हस्तांतरण (DBT)\n\n"
          "📌 सूचना: जिल्हा आदिवासी अधिकाऱ्यांनी उत्पन्न प्रमाणपत्र मंजूर केल्यानंतर ५ ते ७ कामकाजाच्या दिवसांत रक्कम थेट खात्यात जमा होईल.";
      chips = ['अर्ज स्थिती तपासा', 'NPCI आधार तपासणी', 'आदिवासी कार्यालयाशी संपर्क'];
    } else if (lang == 'TE') {
      text =
          "💳 దరఖాస్తు సంఖ్య ${app['applicationId']} కొరకు DBT మరియు చెల్లింపు వివరాలు:\n\n"
          "• ఆధార్-బ్యాంక్ సీడింగ్: ✅ సక్రియంగా ఉంది & NPCI మ్యాప్ చేయబడింది\n"
          "• బ్యాంక్ ఖాతా: ${app['bankName']}\n"
          "• మంజూరైన మొత్తం: ${app['disbursementAmount']}\n"
          "• చెల్లింపు విధానం: PFMS డైరెక్ట్ బెనిఫిట్ ట్రాన్స్‌ఫర్ (DBT)\n\n"
          "📌 గమనిక: జిల్లా గిరిజన అధికారి మీ ఆదాయ ధృవీకరణ పత్రాన్ని ఆమోదించిన 5-7 పని దినాలలో నిధులు నేరుగా జమ చేయబడతాయి.";
      chips = ['దరఖాస్తు స్థితిని తనిఖీ చేయండి', 'ఆధార్ NPCI పోర్టల్', 'అధికారులను సంప్రదించండి'];
    } else if (lang == 'TA') {
      text =
          "💳 விண்ணப்ப எண் ${app['applicationId']}க்கான DBT மற்றும் கட்டண விவரங்கள்:\n\n"
          "• ஆதார்-வங்கி இணைப்பு: ✅ செயலில் உள்ளது & NPCI இணைக்கப்பட்டுள்ளது\n"
          "• வங்கிக் கணக்கு: ${app['bankName']}\n"
          "• அனுமதிக்கப்பட்ட தொகை: ${app['disbursementAmount']}\n"
          "• கட்டண முறை: PFMS நேரடி பலன் பரிமாற்றம் (DBT)\n\n"
          "📌 குறிப்பு: மாவட்ட பழங்குடியினர் நல அலுவலர் உங்கள் சான்றிதழைச் சரிபார்த்த 5-7 வேலை நாட்களில் பணம் உங்கள் கணக்கில் வரவு வைக்கப்படும்.";
      chips = ['விண்ணப்ப நிலை சரிபார்', 'NPCI ஆதார் தளம்', 'அலுவலரை தொடர்பு கொள்ளவும்'];
    } else {
      text =
          "💳 DBT & Payment Status for ${app['applicationId']}:\n\n"
          "• Aadhaar-Bank Seeding: ✅ Active & NPCI Mapped\n"
          "• Bank Account: ${app['bankName']}\n"
          "• Sanction Amount: ${app['disbursementAmount']}\n"
          "• Payment Gateway: PFMS Direct Benefit Transfer\n\n"
          "📌 Note: Once DTWO verifies your renewed Income Certificate, the funds will be disbursed directly into your bank account within 5-7 working days.";
      chips = [
        'Check Application Status',
        'NPCI Aadhaar portal',
        'Contact Tribal Officer',
      ];
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      suggestionChips: chips,
    );
  }

  ChatMessage _generateIncomeRenewalResponse({required String lang}) {
    String text;
    List<String> chips;

    if (lang == 'HI') {
      text =
          "📝 आय प्रमाण पत्र (वित्त वर्ष 2024-25) का नवीनीकरण कैसे करें:\n\n"
          "1. ऑनलाइन: अपने राज्य के सेवा पोर्टल (जैसे महाराष्ट्र में 'आपले सरकार', ई-डिस्ट्रिक्ट) पर राजस्व विभाग से आवेदन करें।\n"
          "2. ऑफलाइन: राशन कार्ड और तलाठी/पटवारी रिपोर्ट के साथ तहसील कार्यालय में आवेदन करें।\n"
          "3. नया प्रमाण पत्र मिलने पर 'दस्तावेज़' टैब में जाकर सीधे अपलोड करें।\n"
          "4. यदि प्रमाण पत्र पर डिजिटल बारकोड/क्यूआर कोड है, तो डिजिवॉल्ट इसे 60 सेकंड में स्वतः सत्यापित कर लेगा!";
      chips = ['नया प्रमाण पत्र अपलोड करें', 'आवेदन की स्थिति जांचें', 'सहायता डेस्क'];
    } else if (lang == 'MR') {
      text =
          "📝 उत्पन्न प्रमाणपत्र (सन २०२४-२५) नूतनीकरण कसे करावे:\n\n"
          "1. ऑनलाइन: 'आपले सरकार' पोर्टलवर महसूल विभागांतर्गत अर्ज करा.\n"
          "2. ऑफलाइन: रेशनकार्ड, तलाठी अहवाल आणि फॉर्म १६ सह स्थानिक तहसील कार्यालयात भेट द्या.\n"
          "3. मिळालेले नवीन प्रमाणपत्र 'कागदपत्रे' टॅबमध्ये किंवा वरील 'पुनरावलोकन करा' बटणावर क्लिक करून अपलोड करा.\n"
          "4. डिजिटल क्यूआर कोड असलेले प्रमाणपत्र डिजिव्हॉल्ट ६० सेकंदांत थेट पडताळणी करेल!";
      chips = ['नवीन प्रमाणपत्र अपलोड करा', 'अर्ज स्थिती तपासा', 'DTWO मदत केंद्र'];
    } else if (lang == 'TE') {
      text =
          "📝 ఆదాయ ధృవీకరణ పత్రం (FY 2024-25) పునరుద్ధరించడం ఎలా:\n\n"
          "1. ఆన్‌లైన్: మీ రాష్ట్ర మీసేవా లేదా ఇ-డిస్ట్రిక్ట్ పోర్టల్ ద్వారా రెవెన్యూ సేవల్లో దరఖాస్తు చేయండి.\n"
          "2. ఆఫ్‌లైన్: రేషన్ కార్డ్ మరియు తహశీల్దార్ కార్యాలయంలో దరఖాస్తు సమర్పించండి.\n"
          "3. నూతన ధృవీకరణ పత్రం పొందిన తర్వాత 'పత్రాలు' విభాగంలో అప్‌లోడ్ చేయండి.\n"
          "4. డిజిటల్ క్యూఆర్ కోడ్ ఉన్నట్లయితే డిజివాల్ట్ 60 సెకన్లలో ఆటోమేటిక్‌గా ధృవీకరిస్తుంది!";
      chips = ['కొత్త పత్రాన్ని అప్‌లోడ్ చేయండి', 'దరఖాస్తు స్థితి', 'సహాయ డెస్క్'];
    } else if (lang == 'TA') {
      text =
          "📝 வருமானச் சான்றிதழை (நிதியாண்டு 2024-25) புதுப்பிப்பது எப்படி:\n\n"
          "1. ஆன்லைன்: உங்கள் மாநில இ-சேவை / இ-மாவட்டம் போர்டல் மூலம் விண்ணப்பிக்கவும்.\n"
          "2. ஆஃப்லைன்: ரேஷன் கார்டு மற்றும் வருவாய் வட்டாட்சியர் அலுவலகம் மூலம் பெறவும்.\n"
          "3. புதிய சான்றிதழைப் பெற்றவுடன் 'ஆவணங்கள்' பகுதியில் பதிவேற்றவும்.\n"
          "4. டிஜிட்டல் QR குறியீடு உள்ள சான்றிதழை டிஜிவால்ட் 60 வினாடிகளில் சரிபார்க்கும்!";
      chips = ['சான்றிதழ் பதிவேற்று', 'விண்ணப்ப நிலை', 'உதவி மையம்'];
    } else {
      text =
          "📝 How to Renew Your Income Certificate (FY 24–25):\n\n"
          "1. Online: Visit state portal (e.g., Aaple Sarkar, e-District, or MeeSeva) under Revenue Services.\n"
          "2. Offline: Visit your local Tahsil / Taluka office with Ration Card, Salary slip / Form 16, or Talathi report.\n"
          "3. Upload the document in the 'Documents' tab or tap 'Review Income Certificate' above.\n"
          "4. If issued digitally with QR, DigiVault will automatically verify it in under 60 seconds!";
      chips = [
        'Upload New Certificate',
        'Check Application Status',
        'Speak to DTWO Helpdesk',
      ];
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      suggestionChips: chips,
    );
  }

  ChatMessage _generateDefaultMoTAResponse(String query, {required String lang}) {
    final clean = query.toLowerCase();
    String text;
    List<String> chips = [
      JagoStrings.get('checkEligibility', lang),
      JagoStrings.get('checkStatus', lang),
      JagoStrings.get('documentsRequired', lang),
      JagoStrings.get('dbtStatus', lang),
    ];

    // Check for specific app-related questions
    if (clean.contains('how to apply') ||
        clean.contains('apply') ||
        clean.contains('आवेदन कैसे') ||
        clean.contains('अर्ज कसा') ||
        clean.contains('దరఖాస్తు చేయడం ఎలా')) {
      if (lang == 'HI') {
        text = "📝 धृति (Dhriti) ऐप में छात्रवृत्ति के लिए आवेदन कैसे करें:\n\n"
            "1. 'होम' (Home) स्क्रीन पर जाएं और 'Apply Now' या किसी पात्र योजना पर टैप करें।\n"
            "2. अपनी कक्षा/डिग्री के अनुसार छात्रवृत्ति चुनें (जैसे पोस्ट-मैट्रिक छात्रवृत्ति)।\n"
            "3. आपके दस्तावेज़ (जाति और आय प्रमाण पत्र) 'डिजिव्हॉल्ट' (DigiVault) से स्वचालित रूप से लिंक हो जाएंगे।\n"
            "4. अपने विवरण की समीक्षा करें और 'Submit Application' पर क्लिक करें। आपका आवेदन तुरंत संबंधित संस्थान और कल्याण अधिकारी को भेज दिया जाएगा!";
        chips = ['पात्रता जांचें', 'दस्तावेज आवश्यकता', 'आवेदन स्थिति'];
      } else if (lang == 'MR') {
        text = "📝 धृती (Dhriti) ॲपमध्ये शिष्यवृत्तीसाठी अर्ज कसा करावा:\n\n"
            "1. 'होम' स्क्रीनवर जा आणि 'Apply Now' किंवा संबंधित योजनेवर क्लिक करा.\n"
            "2. तुमच्या शिक्षणानुसार योजना निवडा (उदा. पोस्ट-मॅट्रिक शिष्यवृत्ती).\n"
            "3. तुमची कागदपत्रे 'डिजिव्हॉल्ट' (DigiVault) मधून थेट जोडली जातील.\n"
            "4. माहिती तपासा आणि 'Submit Application' वर क्लिक करा. अर्ज थेट संबंधित अधिकाऱ्याकडे जमा होईल!";
        chips = ['पात्रता तपासा', 'कागदपत्रे', 'अर्ज स्थिती'];
      } else if (lang == 'TE') {
        text = "📝 ధృతి (Dhriti) యాప్‌లో స్కాలర్‌షిప్ కోసం ఎలా దరఖాస్తు చేయాలి:\n\n"
            "1. 'హోమ్' స్క్రీన్‌కి వెళ్లి 'Apply Now' బటన్‌పై నొక్కండి.\n"
            "2. మీ కోర్సు ప్రకారం తగిన స్కాలర్‌షిప్ పథకాన్ని ఎంచుకోండి (ఉదా. పోస్ట్-మెట్రిక్).\n"
            "3. మీ ధృవీకరణ పత్రాలు 'డిజివాల్ట్' (DigiVault) నుండి ఆటోమేటిక్‌గా జతచేయబడతాయి.\n"
            "4. వివరాలను సమీక్షించి 'Submit Application' పై నొక్కండి!";
        chips = ['అర్హత తనిఖీ', 'పత్రాలు', 'దరఖాస్తు స్థితి'];
      } else {
        text = "📝 How to Apply for a Scholarship in the Dhriti App:\n\n"
            "1. Go to the 'Home' screen and tap 'Apply Now' or select an eligible scheme card.\n"
            "2. Choose your scheme (e.g. Post-Matric Scholarship for ST Students).\n"
            "3. Your statutory documents (Caste & Income certificates) are auto-fetched from DigiVault.\n"
            "4. Review your profile details and tap 'Submit Application'. Your application is instantly routed to your Institute & District Welfare Officer (DWO)!";
        chips = ['Check Eligibility', 'Required Documents', 'Track Status'];
      }
    } else if (clean.contains('digivault') ||
        clean.contains('upload document') ||
        clean.contains('डिजिव्हॉल्ट') ||
        clean.contains('दस्तावेज अपलोड') ||
        clean.contains('कागदपत्रे')) {
      if (lang == 'HI') {
        text = "📂 डिजिव्हॉल्ट (DigiVault) क्या है और दस्तावेज़ कैसे देखें:\n\n"
            "• डिजिव्हॉल्ट आपका सुरक्षित डिजिटल लॉकर है जो डिजिलॉकर (DigiLocker) API से जुड़ा है।\n"
            "• यह आपके जाति प्रमाण पत्र, आय प्रमाण पत्र और 10वीं/12वीं अंकपत्र को तुरंत सत्यापित करता है।\n"
            "• यदि किसी अधिकारी ने दस्तावेज़ में त्रुटि बताई है, तो आप डिजिव्हॉल्ट में जाकर 1-क्लिक में नया प्रमाण पत्र अपलोड कर सकते हैं।\n"
            "• इसे देखने के लिए नीचे दिए गए नेविगेशन बार में 'DigiVault' टैब पर टैप करें।";
      } else {
        text = "📂 What is DigiVault & How to Manage Documents:\n\n"
            "• DigiVault is your statutory digital locker integrated with DigiLocker API Setu.\n"
            "• It auto-verifies your ST Caste Certificate, Income Certificate, Marksheets, and Passbook with verified green badges.\n"
            "• If an officer flags an outdated document, you can re-upload your updated certificate directly in DigiVault in 1-click.\n"
            "• Access it anytime by tapping the 'DigiVault' tab in the bottom navigation bar.";
      }
      chips = ['Upload New Certificate', 'Check Status', 'DBT Status'];
    } else if (clean.contains('language') ||
        clean.contains('भाषा') ||
        clean.contains('భాష') ||
        clean.contains('மொழி')) {
      if (lang == 'HI') {
        text = "🌐 भाषा कैसे बदलें (How to Change Language):\n\n"
            "• ऐप में ऊपर दिए गए 'भाषा' (Language) आइकन पर टैप करें, या\n"
            "• 'Profile' टैब -> 'Settings' -> 'Language' पर जाएं।\n"
            "• धृति ऐप 5 भाषाओं का समर्थन करता है: English, हिंदी, मराठी, తెలుగు, और தமிழ்।\n"
            "• आप जागो (JAGO) से अपनी पसंदीदा भाषा में बोलकर या लिखकर भी बात कर सकते हैं!";
      } else {
        text = "🌐 How to Change Language in the Dhriti App:\n\n"
            "• Tap the Language icon on the top app bar, or\n"
            "• Go to the 'Profile' tab -> 'Settings' -> 'Language'.\n"
            "• Dhriti supports 5 languages: English, Hindi (हिंदी), Marathi (मराठी), Telugu (తెలుగు), and Tamil (தமிழ்).\n"
            "• You can also converse with JAGO by voice or text in any of these languages!";
      }
      chips = ['English', 'हिंदी', 'मराठी', 'తెలుగు', 'தமிழ்'];
    } else if (clean.contains('receipt') ||
        clean.contains('रसीद') ||
        clean.contains('पावती') ||
        clean.contains('రసీదు')) {
      if (lang == 'HI') {
        text = "🧾 भुगतान रसीद (Payment Receipt) कैसे प्राप्त करें:\n\n"
            "1. नीचे दिए गए नेविगेशन में 'Payments' टैब पर टैप करें।\n"
            "2. आपको प्रत्यक्ष लाभ अंतरण (DBT) द्वारा बैंक खाते में जमा की गई राशि और UTR नंबर दिखाई देगा।\n"
            "3. आधिकारिक सरकारी रसीद देखने और डाउनलोड करने के लिए 'View Receipt' पर क्लिक करें!";
      } else {
        text = "🧾 How to View & Download Your Payment Receipt:\n\n"
            "1. Tap the 'Payments' tab in the bottom navigation bar.\n"
            "2. View your Direct Benefit Transfer (DBT) credit history, credited date, and PFMS UTR number.\n"
            "3. Tap 'View Receipt' to preview and download the official MoTA disbursement receipt!";
      }
      chips = ['Check DBT Status', 'View Application', 'Speak to Helpdesk'];
    } else if (lang == 'HI') {
      text =
          "मैं जागो (JAGO) हूँ, धृति (Dhriti) और जनजातीय कार्य मंत्रालय (MoTA) का आधिकारिक AI सहायक। मैं आपकी इन सभी विषयों में सहायता कर सकता हूँ:\n\n"
          "• छात्रवृत्ति आवेदन की स्थिति और 4-चरणीय सत्यापन ट्रैक करना\n"
          "• नई छात्रवृत्ति योजनाओं के लिए पात्रता जांचना और आवेदन करना\n"
          "• डिजिव्हॉल्ट (DigiVault) में जाति व आय प्रमाण पत्र अपलोड/सत्यापित करना\n"
          "• आधार-NPCI बैंक डीबीटी (DBT) भुगतान स्थिति व रसीद देखना\n"
          "• ऐप नेविगेशन, भाषा बदलने और सामान्य सहायता\n\n"
          "कृपया ऐप से संबंधित अपना कोई भी प्रश्न पूछें या नीचे दिए गए विकल्पों में से चुनें।";
    } else if (lang == 'MR') {
      text =
          "मी जागो (JAGO) आहे, धृती (Dhriti) आणि आदिवासी कार्य मंत्रालय (MoTA) चा अधिकृत AI सहाय्यक. मी तुम्हाला खालील सर्व बाबींमध्ये मदत करू शकतो:\n\n"
          "• शिष्यवृत्ती अर्जाची थेट स्थिती व पडताळणी तपासणे\n"
          "• विविध योजनांसाठी पात्रता तपासणे व नवीन अर्ज करणे\n"
          "• डिजिव्हॉल्ट (DigiVault) मध्ये जात व उत्पन्न प्रमाणपत्रे अपलोड करणे\n"
          "• आधार-बँक डीबीटी (DBT) पेमेंट जमा तपासणे व पावती मिळवणे\n"
          "• ॲप वापरणे, भाषा बदलणे व इतर कोणतीही मदत\n\n"
          "कृपया आपला कोणताही प्रश्न विचारा किंवा खालील पर्यायांवर क्लिक करा.";
    } else if (lang == 'TE') {
      text =
          "నేను జాగో (JAGO), ధృతి (Dhriti) & గిరిజన వ్యవహారాల మంత్రిత్వ శాఖ (MoTA) అధికారిక AI సహాయకుడను. నేను మీకు సహాయం చేయగలను:\n\n"
          "• స్కాలర్‌షిప్ దరఖాస్తు తాజా స్థితిని తనిఖీ చేయడం\n"
          "• అర్హత తనిఖీ చేసి నూతన స్కాలర్‌షిప్‌కు దరఖాస్తు చేసుకోవడం\n"
          "• డిజివాల్ట్ (DigiVault) లో పత్రాలను అప్‌లోడ్ & ధృవీకరించడం\n"
          "• ఆధార్-బ్యాంక్ DBT చెల్లింపు స్థితి మరియు రసీదులు పొందడం\n"
          "• యాప్ ఫీచర్లు మరియు భాషను మార్చుకోవడం\n\n"
          "దయచేసి యాప్‌కు సంబంధించిన మీ ప్రశ్నను అడగండి లేదా క్రింది ఎంపికలను ఎంచుకోండి.";
    } else if (lang == 'TA') {
      text =
          "நான் ஜாகோ (JAGO), திரிதி (Dhriti) மற்றும் பழங்குடியினர் விவகார அமைச்சகத்தின் (MoTA) அதிகாரப்பூர்வ AI உதவியாளர். நான் உதவ முடியும்:\n\n"
          "• உதவித்தொகை விண்ணப்ப நிலையை நிகழ்நேரத்தில் அறிய\n"
          "• தகுதியான திட்டங்களை அறிந்து புதிய விண்ணப்பம் சமர்ப்பிக்க\n"
          "• டிஜிவால்ட்டில் (DigiVault) சான்றிதழ்களை பதிவேற்ற\n"
          "• ஆதார் மற்றும் வங்கி DBT கட்டண விவரங்கள் & ரசீது பெற\n"
          "• பயன்பாட்டைப் பயன்படுத்துதல் மற்றும் மொழி மாற்றுதல்\n\n"
          "தயவுசெய்து உங்கள் கேள்வியைக் கேளுங்கள் அல்லது கீழே உள்ள தேர்வுகளில் ஒன்றைத் தேர்ந்தெடுக்கவும்.";
    } else {
      text =
          "I am JAGO, your official AI assistant in the Dhriti app for the Ministry of Tribal Affairs (MoTA). I can help you with all app features:\n\n"
          "• Tracking your scholarship application through 4-stage verification\n"
          "• Applying for eligible MoTA schemes with 1-click submission\n"
          "• Managing statutory ST certificates inside DigiVault\n"
          "• Checking Aadhaar-linked DBT bank disbursement & downloading receipts\n"
          "• Navigating the app, changing languages, and resolving document flags\n\n"
          "Feel free to ask any question about the app or choose a quick topic below.";
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      suggestionChips: chips,
    );
  }

  /// Calls Google Gemini API with comprehensive Dhriti app knowledge grounding
  Future<String?> _callGeminiApi(String query, String languageCode) async {
    final profile = await _repository.getStudentProfile();
    final app = await _repository.getActiveApplication();

    final systemInstruction =
        "You are JAGO (जागो), the official multilingual AI guidance assistant inside the 'Dhriti' (धृति) mobile application developed for the Ministry of Tribal Affairs (MoTA), Government of India.\n\n"
        "APP CONTEXT & ARCHITECTURE (DHRITI APP):\n"
        "• Mission: Empowering Scheduled Tribe (ST) scholars across India with paperless statutory verification, DigiLocker integration, transparent status tracking, and direct Aadhaar-NPCI DBT bank disbursement.\n"
        "• Five Main Bottom Navigation Tabs:\n"
        "  1. 'Home' (घर): Displays active scholarship progress, eligible scheme recommendation cards, quick action tiles (Check Status, DigiVault, Eligibility Radar, Helpdesk), and the floating JAGO assistant.\n"
        "  2. 'Applications' (आवेदन): Live tracking of submitted applications with a 4-stage verification timeline: (1) Institute Verification -> (2) District Welfare Officer (DWO) -> (3) State Welfare Officer (SWO) -> (4) DBT Bank Disbursement via PFMS. Allows viewing full application details.\n"
        "  3. 'DigiVault' (डिजिव्हॉल्ट): Paperless document locker connected with DigiLocker API Setu. Automatically verifies ST Caste Certificate, Income Certificate, 10th/12th Marksheets, and Bank Passbook with green verification badges. Enables 1-click re-upload for any deficiency.\n"
        "  4. 'Payments' (भुगतान / DBT): Direct Benefit Transfer tracker displaying credited amounts (e.g. ₹15,000 - ₹20,000), date credited, bank account last 4 digits, and PFMS UTR reference numbers. Allows students to preview and download official payment receipts.\n"
        "  5. 'Profile' (प्रोफाइल): Displays student's full name, masked Aadhaar (•••• •••• 4821), APAAR ID (One Nation One Student ID), tribe/community (e.g. Bhil, Gond, Santhal), state domicile, annual family income, and settings.\n\n"
        "• Key Workflows in the App:\n"
        "  - How to Apply: Tap 'Apply Now' on Home or Schemes screen -> select eligible scheme -> documents are auto-fetched from DigiVault -> review and tap 'Submit Application'.\n"
        "  - How to Check Status: Go to Home -> 'Check Status' or the 'Applications' tab to see real-time stage progress.\n"
        "  - How to Fix Document Deficiency: If an officer flags an outdated certificate, a red alert banner appears with a 'Resolve' action. Upload the updated certificate in DigiVault, which notifies the officer in real-time.\n"
        "  - How to Change Language: Tap the Language icon on the top bar or go to Profile -> Settings -> Language. Dhriti supports 5 languages: English, Hindi (हिंदी), Marathi (मराठी), Telugu (తెలుగు), and Tamil (தமிழ்).\n"
        "  - Floating JAGO Assistant: JAGO is always accessible across EVERY screen of the app as a draggable floating button. Students can tap to type or speak by voice in their native language.\n"
        "  - MoTA Central Schemes:\n"
        "    • Post-Matric Scholarship for ST Students (Class 11 to Ph.D., annual family income <= ₹2.5 Lakh)\n"
        "    • Pre-Matric Scholarship for ST Students (Classes 9 & 10, annual family income <= ₹2.5 Lakh)\n"
        "    • National Overseas Scholarship for ST (Master's & Ph.D. abroad, annual income <= ₹6.0 Lakh)\n"
        "    • National Fellowship & Scholarship for Higher Education of ST Students\n\n"
        "STUDENT CONTEXT:\n"
        "• Student Name: ${profile['name'] ?? 'Student'}\n"
        "• Community / Category: ${profile['category'] ?? 'Scheduled Tribe (ST)'}\n"
        "• Institution: ${profile['institution'] ?? 'Affiliated College'}\n"
        "• Active Application: ${app['schemeName'] ?? 'Post-Matric Scholarship for ST Students'} (Status: ${app['status'] ?? 'Under Verification'})\n"
        "• DBT Status: ${app['dbtStatus'] ?? 'Aadhaar Seeded'}\n\n"
        "CRITICAL INSTRUCTIONS:\n"
        "1. Response Language: The user is communicating in language code '$languageCode'. You MUST reply 100% in this language ($languageCode: English if EN, Hindi if HI, Marathi if MR, Telugu if TE, Tamil if TA). Do not mix languages unless mentioning official scheme names.\n"
        "2. Answering Questions: When asked ANY question about the app (how to apply, how to check status, how to use DigiVault, how to get receipts, how to change language, how DBT works, who JAGO is), give clear, step-by-step, actionable guidance referencing the exact tabs, buttons, or features in the Dhriti app.\n"
        "3. Tone: Warm, respectful, empathetic, and encouraging for tribal students.";

    final url = Uri.parse(ApiConstants.geminiEndpoint);
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'role': 'user',
            'parts': [
              {
                'text':
                    "$systemInstruction\n\nStudent question in $languageCode: $query"
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.3,
          'maxOutputTokens': 550,
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
      return text as String?;
    } else {
      debugPrint('Gemini API returned error: ${response.statusCode} - ${response.body}');
      return null;
    }
  }
}
