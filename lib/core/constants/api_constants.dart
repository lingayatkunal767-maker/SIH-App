// api_constants.dart

class ApiConstants {
  // Set your Gemini API key here when available, or leave empty to use offline domain knowledge
  static const String geminiApiKey = 'AQ.Ab8RN6K1PvY-JHXMF5Cd6Aei0pQJt2uIvbwYoxuArtUEYFEuFg';

  // Recommended default model
  static const String geminiModel = 'gemini-2.5-flash';

  static String get geminiEndpoint =>
      'https://generativelanguage.googleapis.com/v1beta/models/$geminiModel:generateContent?key=$geminiApiKey';
}
