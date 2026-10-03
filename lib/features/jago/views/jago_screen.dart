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

  void _handleVoiceInput() async {
    final lang = _viewModel.currentLanguage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(JagoStrings.get('listeningPrompt', lang)),
        duration: const Duration(seconds: 2),
        backgroundColor: _brown,
      ),
    );

    final speechText = await _viewModel.voiceService.listenForQuery();
    if (speechText != null && speechText.isNotEmpty && mounted) {
      _handleSend(speechText);
    }
  }

  void _showLanguageSelector() {
    final lang = _viewModel.currentLanguage;

    showModalBottomSheet(
      context: context,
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

        return Container(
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
                      _viewModel.voiceService.speakText(msg.text);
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
          tooltip: JagoStrings.get('resetConversation', lang),
          onPressed: () => _viewModel.clearConversation(),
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
