import 'package:flutter/material.dart';
import 'package:sih_app/features/jago/models/chat_message.dart';
import 'package:sih_app/features/jago/services/jago_ai_service.dart';
import 'package:sih_app/features/jago/services/jago_voice_service.dart';
import 'package:sih_app/features/jago/utils/jago_localization.dart';

class JagoViewModel extends ChangeNotifier {
  final JagoAIService _aiService;
  final JagoVoiceService _voiceService;

  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  String _currentLanguage = 'EN';

  JagoViewModel({
    JagoAIService? aiService,
    JagoVoiceService? voiceService,
    String initialLanguage = 'EN',
  })  : _aiService = aiService ?? JagoAIService(),
        _voiceService = voiceService ?? JagoVoiceService(),
        _currentLanguage = initialLanguage {
    _voiceService.addListener(notifyListeners);
    _initChat();
  }

  @override
  void dispose() {
    _voiceService.removeListener(notifyListeners);
    super.dispose();
  }

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;
  String get currentLanguage => _currentLanguage;
  JagoVoiceService get voiceService => _voiceService;

  void setLanguage(String lang) {
    _currentLanguage = lang.toUpperCase();
    if (_messages.length == 1 && !_messages.first.isUser) {
      _messages[0] = _createWelcomeMessage(_currentLanguage);
    }
    notifyListeners();
  }

  void _initChat() {
    // Removed duplicate welcome message as requested by user
    // _messages.add(_createWelcomeMessage(_currentLanguage));
  }

  ChatMessage _createWelcomeMessage(String lang) {
    String text;
    if (lang == 'HI') {
      text =
          "नमस्ते, मैं जागो हूँ, जनजातीय कार्य मंत्रालय (MoTA) का आधिकारिक सहायक।\nआज मैं आपकी किस प्रकार सहायता कर सकता हूँ?";
    } else if (lang == 'MR') {
      text =
          "नमस्कार, मी जागो आहे, आदिवासी कार्य मंत्रालय (MoTA) चा अधिकृत सहाय्यक.\nआज मी तुम्हाला शिष्यवृत्तीसाठी कशी मदत करू शकतो?";
    } else if (lang == 'TE') {
      text =
          "నమస్కారం, నేను జాగో, గిరిజన మంత్రిత్వ శాఖ అధికారిక సహాయకుడు.\nఈరోజు నేను మీకు ఎలా సహాయపడగలను?";
    } else if (lang == 'TA') {
      text =
          "வணக்கம், நான் ஜாகோ, பழங்குடியினர் விவகார அமைச்சகத்தின் அதிகாரப்பூர்வ உதவியாளர்.\nஇன்று நான் உங்களுக்கு எவ்வாறு உதவ முடியும்?";
    } else {
      text =
          "Hi, I'm JAGO, your Ministry of Tribal Affairs assistant.\nHow can I help you with your scholarship today?";
    }

    return ChatMessage(
      id: 'welcome-1',
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      suggestionChips: [
        JagoStrings.get('checkEligibility', lang),
        JagoStrings.get('checkStatus', lang),
        JagoStrings.get('documentsRequired', lang),
        JagoStrings.get('dbtStatus', lang),
      ],
    );
  }

  Future<void> sendMessage(
    String query, {
    VoidCallback? onReviewIncome,
    VoidCallback? onViewApplication,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    // 1. Add user message
    final userMsg = ChatMessage(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMsg);
    _isTyping = true;
    notifyListeners();

    // 2. Fetch AI response (with slight natural delay for realism)
    await Future.delayed(const Duration(milliseconds: 600));

    final botResponse = await _aiService.getResponse(
      query: trimmed,
      languageCode: _currentLanguage,
      onReviewIncomeAction: onReviewIncome,
      onViewApplicationAction: onViewApplication,
    );

    _isTyping = false;
    _messages.add(botResponse);
    notifyListeners();
  }

  void clearConversation() {
    _messages.clear();
    _initChat();
    notifyListeners();
  }

  /// Re-query Supabase and fetch fresh live status into the conversation
  Future<void> refreshAndCheckStatus({
    VoidCallback? onReviewIncome,
    VoidCallback? onViewApplication,
  }) async {
    _messages.clear();
    _isTyping = true;
    notifyListeners();

    final botResponse = await _aiService.getResponse(
      query: 'status',
      languageCode: _currentLanguage,
      onReviewIncomeAction: onReviewIncome,
      onViewApplicationAction: onViewApplication,
    );

    _isTyping = false;
    _messages.add(botResponse);
    notifyListeners();
  }
}
