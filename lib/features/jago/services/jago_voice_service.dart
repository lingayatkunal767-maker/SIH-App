import 'package:flutter/foundation.dart';

/// JagoVoiceService handles Speech-to-Text (STT) and Text-to-Speech (TTS)
/// for tribal vernacular voice interactions.
class JagoVoiceService extends ChangeNotifier {
  bool _isListening = false;
  bool _isSpeaking = false;

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;

  /// Simulates / invokes speech recognition
  Future<String?> listenForQuery() async {
    _isListening = true;
    notifyListeners();

    // Voice recognition duration
    await Future.delayed(const Duration(seconds: 3));

    _isListening = false;
    notifyListeners();

    // Sample voice recognized query (can be connected to speech_to_text package)
    return "What is the status of my Post-Matric Scholarship application?";
  }

  void stopListening() {
    _isListening = false;
    notifyListeners();
  }

  /// Speaks out bot response (TTS)
  Future<void> speakText(String text) async {
    _isSpeaking = true;
    notifyListeners();

    // Simulate speech playback
    await Future.delayed(const Duration(seconds: 4));

    _isSpeaking = false;
    notifyListeners();
  }

  void stopSpeaking() {
    _isSpeaking = false;
    notifyListeners();
  }
}
