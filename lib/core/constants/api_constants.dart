// api_constants.dart

class ApiConstants {
  // Set your Gemini API key here when available, or pass via --dart-define=GEMINI_API_KEY=your_key
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: 'AQ.Ab8RN6K1PvY-JHXMF5Cd6Aei0pQJt2uIvbwYoxuArtUEYFEuFg',
  );

  // Recommended default model
  static const String geminiModel = 'gemini-2.5-flash';

  static String get geminiEndpoint =>
      'https://generativelanguage.googleapis.com/v1beta/models/$geminiModel:generateContent?key=$geminiApiKey';

  // Sarvam AI Voice APIs (Saaras STT & Bulbul TTS for 10+ Indian Languages)
  // Set your Sarvam AI subscription key from https://dashboard.sarvam.ai
  static const String sarvamApiKey = 'sk_zam2hffs_VR4nH1l8VghMnkJMjAZy22wA';
  static const String sarvamSttEndpoint = 'https://api.sarvam.ai/speech-to-text';
  static const String sarvamTtsEndpoint = 'https://api.sarvam.ai/text-to-speech';
}
