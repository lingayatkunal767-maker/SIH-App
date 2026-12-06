import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:sih_app/features/jago/services/sarvam_ai_service.dart';

/// JagoVoiceService handles real Speech-to-Text (STT) and voice interactions
/// for tribal vernacular scholarship assistance via Sarvam AI & device STT.
class JagoVoiceService extends ChangeNotifier {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final SarvamAIService _sarvamAI = SarvamAIService();

  bool _isInitialized = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _hasPermission = false;
  String _recognizedText = '';
  double _soundLevel = 0.0;
  String? _lastError;

  JagoVoiceService() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      final playing = state == PlayerState.playing;
      if (_isSpeaking != playing) {
        _isSpeaking = playing;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isInitialized => _isInitialized;
  bool get hasPermission => _hasPermission;
  String get recognizedText => _recognizedText;
  double get soundLevel => _soundLevel;
  String? get lastError => _lastError;
  SarvamAIService get sarvamAI => _sarvamAI;

  /// Map app language codes (e.g. EN, HI, MR, TE, TA, GU, BN, OR) to STT locale tags
  static String mapLanguageToLocale(String lang) {
    switch (lang.toUpperCase()) {
      case 'HI':
        return 'hi_IN';
      case 'MR':
        return 'mr_IN';
      case 'TE':
        return 'te_IN';
      case 'TA':
        return 'ta_IN';
      case 'BN':
        return 'bn_IN';
      case 'GU':
        return 'gu_IN';
      case 'OD':
      case 'OR':
        return 'or_IN';
      case 'EN':
      default:
        return 'en_IN';
    }
  }

  /// Initialize Speech-to-Text engine
  Future<bool> initSpeech() async {
    if (_isInitialized) return _hasPermission;
    try {
      _hasPermission = await _speechToText.initialize(
        onError: _handleError,
        onStatus: _handleStatus,
        debugLogging: kDebugMode,
      );
      _isInitialized = true;
      notifyListeners();
      return _hasPermission;
    } catch (e) {
      debugPrint('Speech-to-text initialization exception: $e');
      _hasPermission = false;
      _isInitialized = true;
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _handleError(SpeechRecognitionError error) {
    debugPrint('STT Error: ${error.errorMsg} (permanent: ${error.permanent})');
    _lastError = error.errorMsg;
    _isListening = false;
    notifyListeners();
  }

  void _handleStatus(String status) {
    debugPrint('STT Status: $status');
    if (status == 'listening') {
      _isListening = true;
    } else if (status == 'notListening' || status == 'done') {
      _isListening = false;
    }
    notifyListeners();
  }

  /// Start listening for voice commands in real-time
  Future<void> startListening({
    required void Function(String text, bool isFinal) onResult,
    String languageCode = 'EN',
  }) async {
    _lastError = null;
    _recognizedText = '';

    if (!_isInitialized) {
      final ok = await initSpeech();
      if (!ok) {
        debugPrint('STT could not initialize or permission denied');
        return;
      }
    }

    if (_isListening) {
      await stopListening();
    }

    final localeId = mapLanguageToLocale(languageCode);

    try {
      _isListening = true;
      notifyListeners();

      await _speechToText.listen(
        onResult: (SpeechRecognitionResult result) {
          _recognizedText = result.recognizedWords;
          onResult(result.recognizedWords, result.finalResult);
          notifyListeners();
        },
        onSoundLevelChange: (level) {
          _soundLevel = level;
          notifyListeners();
        },
        listenOptions: stt.SpeechListenOptions(
          localeId: localeId,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: false,
          listenMode: stt.ListenMode.confirmation,
        ),
      );
    } catch (e) {
      debugPrint('Error starting STT listen: $e');
      _isListening = false;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  /// Stop listening
  Future<void> stopListening() async {
    try {
      if (_isListening || _speechToText.isListening) {
        await _speechToText.stop();
      }
    } catch (e) {
      debugPrint('Error stopping STT: $e');
    } finally {
      _isListening = false;
      notifyListeners();
    }
  }

  /// Cancel listening
  Future<void> cancelListening() async {
    try {
      await _speechToText.cancel();
    } catch (e) {
      debugPrint('Error cancelling STT: $e');
    } finally {
      _isListening = false;
      notifyListeners();
    }
  }

  /// Backward compatibility helper for legacy callers
  Future<String?> listenForQuery({String languageCode = 'EN'}) async {
    final ok = await initSpeech();
    if (!ok) {
      return "What is the status of my Post-Matric Scholarship application?";
    }

    String resultText = '';
    await startListening(
      languageCode: languageCode,
      onResult: (text, isFinal) {
        resultText = text;
      },
    );

    int waitCount = 0;
    while (_isListening && waitCount < 30) {
      await Future.delayed(const Duration(milliseconds: 200));
      waitCount++;
    }

    return resultText.isNotEmpty ? resultText : null;
  }

  /// Transcribe audio bytes with Sarvam AI Speech-to-Text (Saaras)
  Future<String?> transcribeWithSarvam(List<int> audioBytes, {String languageCode = 'HI'}) {
    return _sarvamAI.speechToText(
      audioBytes: audioBytes,
      languageCode: languageCode,
    );
  }

  /// Speaks out bot response using Sarvam AI Text-to-Speech (Bulbul:v1)
  /// in native Indic accent (Hindi, Marathi, Telugu, Tamil, etc.)
  Future<void> speakText(String text, {String languageCode = 'EN'}) async {
    _isSpeaking = true;
    notifyListeners();

    try {
      // 1. Synthesize audio with Sarvam AI
      final audioBytes = await _sarvamAI.textToSpeech(
        text: text,
        languageCode: languageCode,
      );

      if (audioBytes != null && audioBytes.isNotEmpty) {
        await _audioPlayer.stop();
        await _audioPlayer.play(BytesSource(Uint8List.fromList(audioBytes)));
        return;
      }
    } catch (e) {
      debugPrint('Sarvam TTS playback exception: $e');
    }

    // 2. Fallback simulation if Sarvam key is absent or request fails
    await Future.delayed(const Duration(seconds: 3));
    _isSpeaking = false;
    notifyListeners();
  }

  /// Stop ongoing audio playback
  Future<void> stopSpeaking() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    _isSpeaking = false;
    notifyListeners();
  }
}
