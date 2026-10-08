import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sih_app/core/providers/locale_provider.dart';
import 'package:sih_app/features/applications/views/application_details_screen.dart';
import 'package:sih_app/features/jago/utils/jago_localization.dart';
import 'package:sih_app/features/jago/viewmodels/jago_viewmodel.dart';
import 'package:sih_app/features/jago/widgets/chat_bubble.dart';
import 'package:sih_app/features/jago/widgets/global_jago_fab.dart';
import 'package:sih_app/features/jago/widgets/suggestion_chip.dart';
import 'package:sih_app/features/jago/widgets/voice_button.dart';

class JagoScreen extends StatefulWidget {
  const JagoScreen({super.key});

  @override
  State<JagoScreen> createState() => _JagoScreenState();
}

class _JagoScreenState extends State<JagoScreen> {
  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _darkBrown = Color(0xFF3E2723);
  static const Color _bgColor = Color(0xFFFBF8F4);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFF5EBE4);
  static const Color _textDark = Color(0xFF1E1E1E);
  static const Color _textLight = Color(0xFF757575);

  late final JagoViewModel _viewModel;
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();
  String? _lastLocaleCode;

  @override
  void initState() {
    super.initState();
    // Hide floating button while JAGO screen is actively opened
    GlobalJagoFab.isVisible.value = false;

    _viewModel = JagoViewModel();
    _viewModel.addListener(_onViewModelUpdate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      final appLocaleCode =
          context.watch<LocaleProvider>().locale?.languageCode ?? 'en';
      final upper = appLocaleCode.toUpperCase();
      if (_lastLocaleCode != upper) {
        _lastLocaleCode = upper;
        _viewModel.setLanguage(upper);
      }
    } catch (_) {}
  }

  void _onViewModelUpdate() {
    setState(() {});
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    // Show floating button again when exiting JAGO screen
    GlobalJagoFab.isVisible.value = true;

    _viewModel.removeListener(_onViewModelUpdate);
    _msgController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _handleSend([String? presetText]) {
    final query = presetText ?? _msgController.text;
    if (query.trim().isEmpty) return;

    _msgController.clear();
    _viewModel.sendMessage(
      query,
      onReviewIncome: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ApplicationDetailsScreen(),
          ),
        );
      },
    );
  }

  void _handleVoiceInput() {
    final lang = _viewModel.currentLanguage;
    String defaultQuery = "What is the status of my Post-Matric Scholarship application?";
    if (lang == 'HI') {
      defaultQuery = "मेरे पोस्ट-मैट्रिक छात्रवृत्ति आवेदन की स्थिति क्या है?";
    } else if (lang == 'MR') {
      defaultQuery = "माझ्या पोस्ट-मॅट्रिक शिष्यवृत्ती अर्जाची स्थिती काय आहे?";
    }

    String recognizedSpeech = '';
    bool isListening = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setSheetState) {
            // Helper to start real speech recognition
            void startListeningInternal() async {
              setSheetState(() => isListening = true);
              await _viewModel.voiceService.startListening(
                languageCode: lang,
                onResult: (text, isFinal) {
                  if (modalContext.mounted) {
                    setSheetState(() {
                      recognizedSpeech = text;
                      if (isFinal) {
                        isListening = false;
                      }
                    });
                  }
                },
              );
            }

            // Start listening when modal opens if not already started
            if (!_viewModel.voiceService.isListening && isListening && recognizedSpeech.isEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                startListeningInternal();
              });
            }

            return SafeArea(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle bar
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFBE9EB),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.record_voice_over, color: Color(0xFF7A3E48), size: 18),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'JAGO Voice Assistant',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF36151C),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFBE9EB),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              lang,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF7A3E48),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Interactive Animated Mic
                      GestureDetector(
                        onTap: () {
                          if (_viewModel.voiceService.isListening) {
                            _viewModel.voiceService.stopListening();
                            setSheetState(() => isListening = false);
                          } else {
                            startListeningInternal();
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: isListening ? 84 : 76,
                          height: isListening ? 84 : 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isListening ? const Color(0xFF7A3E48) : Colors.grey.shade700,
                            boxShadow: isListening
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF7A3E48).withValues(alpha: 0.4),
                                      blurRadius: 22,
                                      spreadRadius: 8,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Icon(
                              isListening ? Icons.mic : Icons.mic_none,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        isListening
                            ? (lang == 'HI'
                                ? 'बोलिए, जागो सुन रहा है...'
                                : (lang == 'MR'
                                    ? 'बोला, जागो ऐकत आहे...'
                                    : 'Listening... Speak your query clearly'))
                            : (lang == 'HI'
                                ? 'माइक पर टैप करके फिर से बोलें'
                                : 'Tap mic to record voice command'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isListening ? const Color(0xFF7A3E48) : Colors.grey.shade700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),

                      // Live Transcribed Text Box
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 60),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: recognizedSpeech.isNotEmpty
                              ? const Color(0xFFFBE9EB)
                              : const Color(0xFFF9F9F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: recognizedSpeech.isNotEmpty
                                ? const Color(0xFF7A3E48).withValues(alpha: 0.3)
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            recognizedSpeech.isNotEmpty
                                ? '"$recognizedSpeech"'
                                : (isListening
                                    ? (lang == 'HI'
                                        ? 'आपकी आवाज़ यहाँ दिखाई देगी...'
                                        : 'Your voice will transcribe here...')
                                    : (lang == 'HI'
                                        ? 'कोई आवाज़ दर्ज नहीं हुई। बोलें या नीचे चुनें।'
                                        : 'No speech detected yet. Speak or tap a quick query below.')),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: recognizedSpeech.isNotEmpty ? FontWeight.w600 : FontWeight.normal,
                              color: recognizedSpeech.isNotEmpty ? const Color(0xFF36151C) : Colors.grey.shade500,
                              fontStyle: recognizedSpeech.isNotEmpty ? FontStyle.italic : FontStyle.normal,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      Text(
                        lang == 'HI' ? 'त्वरित प्रश्न विकल्प:' : 'Or tap a quick command:',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 10),

                      // Quick Command Chips
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.insights, size: 14, color: Color(0xFF7A3E48)),
                            label: Text(
                              lang == 'HI' ? 'आवेदन की स्थिति' : (lang == 'MR' ? 'अर्जाची स्थिती' : 'Application Status'),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7A3E48)),
                            ),
                            backgroundColor: const Color(0xFFFDF7F2),
                            side: const BorderSide(color: Color(0xFFE8D5CE)),
                            onPressed: () {
                              _viewModel.voiceService.stopListening();
                              Navigator.pop(ctx);
                              _handleSend(defaultQuery);
                            },
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.description, size: 14, color: Color(0xFF7A3E48)),
                            label: Text(
                              lang == 'HI' ? 'आवश्यक दस्तावेज़' : (lang == 'MR' ? 'आवश्यक कागदपत्रे' : 'Required Documents'),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7A3E48)),
                            ),
                            backgroundColor: const Color(0xFFFDF7F2),
                            side: const BorderSide(color: Color(0xFFE8D5CE)),
                            onPressed: () {
                              _viewModel.voiceService.stopListening();
                              Navigator.pop(ctx);
                              _handleSend(lang == 'HI' ? "छात्रवृत्ति के लिए कौन से दस्तावेज़ आवश्यक हैं?" : "What documents are required for my scholarship?");
                            },
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.account_balance, size: 14, color: Color(0xFF7A3E48)),
                            label: Text(
                              lang == 'HI' ? 'डीबीटी बैंक स्थिति' : (lang == 'MR' ? 'डीबीटी बँक स्थिती' : 'DBT Bank Status'),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7A3E48)),
                            ),
                            backgroundColor: const Color(0xFFFDF7F2),
                            side: const BorderSide(color: Color(0xFFE8D5CE)),
                            onPressed: () {
                              _viewModel.voiceService.stopListening();
                              Navigator.pop(ctx);
                              _handleSend(lang == 'HI' ? "मेरा डीबीटी बैंक खाता स्टेटस क्या है?" : "What is my DBT bank account status?");
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Send recognized query button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _viewModel.voiceService.stopListening();
                            Navigator.pop(ctx);
                            final queryToSend = recognizedSpeech.trim().isNotEmpty
                                ? recognizedSpeech.trim()
                                : defaultQuery;
                            _handleSend(queryToSend);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7A3E48),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: Text(
                            recognizedSpeech.trim().isNotEmpty
                                ? (lang == 'HI' ? 'यह आवाज़ आदेश भेजें' : 'Send Recorded Voice Command')
                                : (lang == 'HI' ? 'जागो से पूछें (Voice Query)' : 'Send Voice Command'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      _viewModel.voiceService.stopListening();
    });
  }

  void _showLanguageSelector() {
    final lang = _viewModel.currentLanguage;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final languages = [
          {'code': 'EN', 'name': 'English'},
          {'code': 'HI', 'name': 'हिंदी (Hindi)'},
          {'code': 'MR', 'name': 'मराठी (Marathi)'},
          {'code': 'TE', 'name': 'తెలుగు (Telugu)'},
          {'code': 'TA', 'name': 'தமிழ் (Tamil)'},
        ];

        return SafeArea(
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    JagoStrings.get('selectLang', lang),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _darkBrown,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...languages.map((l) {
                    final isSelected = _viewModel.currentLanguage == l['code'];
                    return ListTile(
                      title: Text(
                        l['name']!,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? _brown : _textDark,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: _brown)
                          : null,
                      onTap: () {
                        final code = l['code']!;
                        _viewModel.setLanguage(code);
                        try {
                          Provider.of<LocaleProvider>(context, listen: false)
                              .setLocale(Locale(code.toLowerCase()));
                        } catch (_) {}
                        Navigator.pop(context);
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = _viewModel.currentLanguage;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: _buildAppBar(lang),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              children: [
                _buildWelcomeHeader(lang),
                const SizedBox(height: 16),
                _buildQuickActionChips(lang),
                const SizedBox(height: 24),

                // Dynamic messages
                ..._viewModel.messages.map((msg) {
                  return ChatBubble(
                    message: msg,
                    languageCode: lang,
                    onChipTap: (chip) => _handleSend(chip),
                    onListenTap: () {
                      _viewModel.voiceService.speakText(msg.text, languageCode: lang);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(JagoStrings.get('audioPlaying', lang)),
                          duration: const Duration(seconds: 2),
                          backgroundColor: _brown,
                        ),
                      );
                    },
                  );
                }),

                // Typing indicator
                if (_viewModel.isTyping) _buildTypingIndicator(lang),
              ],
            ),
          ),
          _buildBottomInputArea(lang),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(String lang) {
    return AppBar(
      backgroundColor: _bgColor,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: _textDark),
        onPressed: () => Navigator.of(context).pop(),
      ),
      centerTitle: true,
      title: Column(
        children: [
          Text(
            JagoStrings.get('title', lang),
            style: const TextStyle(
              color: _darkBrown,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          Text(
            JagoStrings.get('subtitle', lang),
            style: const TextStyle(
              color: _textLight,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: _textDark, size: 20),
          tooltip: 'Refresh Status from MoTA Database',
          onPressed: () {
            _viewModel.refreshAndCheckStatus(
              onReviewIncome: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ApplicationDetailsScreen(),
                  ),
                );
              },
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: _brown,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  'RG',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader(String lang) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _brown,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Icon(Icons.smart_toy, color: Colors.white, size: 28),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: RichText(
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      text: TextSpan(
                        text: "${JagoStrings.get('welcomeHi', lang)} ",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: _textDark,
                        ),
                        children: [
                          TextSpan(
                            text: '•',
                            style: TextStyle(
                                color: _brown.withValues(alpha: 0.5)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _showLanguageSelector,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _softPeach,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.translate, size: 14, color: _brown),
                          const SizedBox(width: 4),
                          Text(
                            _viewModel.currentLanguage,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _brown,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down,
                              size: 14, color: _brown),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                JagoStrings.get('welcomeQuestion', lang),
                style: const TextStyle(
                  fontSize: 13.5,
                  color: _textDark,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionChips(String lang) {
    final actions = [
      {
        'icon': Icons.verified_user_outlined,
        'label': JagoStrings.get('checkEligibility', lang),
      },
      {
        'icon': Icons.assignment_outlined,
        'label': JagoStrings.get('checkStatus', lang),
      },
      {
        'icon': Icons.folder_open_outlined,
        'label': JagoStrings.get('documentsRequired', lang),
      },
      {
        'icon': Icons.payments_outlined,
        'label': JagoStrings.get('dbtStatus', lang),
      },
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: actions.map((a) {
        return JagoSuggestionChip(
          icon: a['icon'] as IconData,
          label: a['label'] as String,
          onTap: () => _handleSend(a['label'] as String),
        );
      }).toList(),
    );
  }

  Widget _buildTypingIndicator(String lang) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: _brown,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.smart_toy, color: Colors.white, size: 14),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(_brown),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  JagoStrings.get('analyzing', lang),
                  style: const TextStyle(
                    fontSize: 12,
                    color: _textLight,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInputArea(String lang) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: _cardBg,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            offset: Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_outlined, size: 12, color: _textDark),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  JagoStrings.get('guidanceDesk', lang),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Lang: ${_viewModel.currentLanguage}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: _bgColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFEDE0D6)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 6),
                      JagoVoiceButton(
                        isListening: _viewModel.voiceService.isListening,
                        onTap: _handleVoiceInput,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          focusNode: _inputFocusNode,
                          onSubmitted: (_) => _handleSend(),
                          decoration: InputDecoration(
                            hintText: JagoStrings.get('inputHint', lang),
                            hintStyle: const TextStyle(
                                color: _textLight, fontSize: 13),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _brown,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => _handleSend(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
