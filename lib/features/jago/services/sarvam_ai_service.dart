// lib/features/jago/services/sarvam_ai_service.dart
// Integration with Sarvam AI: Saaras Speech-to-Text and Bulbul Text-to-Speech
// High-accuracy Indic voice models for tribal and vernacular students.

import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:sih_app/core/constants/api_constants.dart';

class SarvamAIService {
  static final SarvamAIService _instance = SarvamAIService._internal();
  factory SarvamAIService() => _instance;
  SarvamAIService._internal();

  /// Maps app language codes (EN, HI, MR, TE, TA, etc.) to Sarvam BCP-47 tags
  static String mapLanguageToSarvamCode(String lang) {
    switch (lang.toUpperCase()) {
      case 'HI':
        return 'hi-IN';
      case 'MR':
        return 'mr-IN';
      case 'TE':
        return 'te-IN';
      case 'TA':
        return 'ta-IN';
      case 'BN':
        return 'bn-IN';
      case 'GU':
        return 'gu-IN';
      case 'KN':
        return 'kn-IN';
      case 'ML':
        return 'ml-IN';
      case 'OD':
      case 'OR':
        return 'od-IN';
      case 'PA':
        return 'pa-IN';
      case 'EN':
      default:
        return 'en-IN';
    }
  }

  /// Converts spoken audio to text via Sarvam AI Saaras model
  Future<String?> speechToText({
    required List<int> audioBytes,
    String languageCode = 'HI',
    String fileName = 'speech.wav',
  }) async {
    final apiKey = ApiConstants.sarvamApiKey.trim();
    if (apiKey.isEmpty) {
      developer.log(
        'Sarvam API key is not set. Skipping Sarvam STT.',
        name: 'SarvamAIService',
      );
      return null;
    }

    try {
      final langTag = mapLanguageToSarvamCode(languageCode);
      final uri = Uri.parse(ApiConstants.sarvamSttEndpoint);

      final request = http.MultipartRequest('POST', uri);
      request.headers['api-subscription-key'] = apiKey;
      request.fields['model'] = 'saaras:v1';
      request.fields['language_code'] = langTag;

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          audioBytes,
          filename: fileName,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final transcript = data['transcript'] as String?;
        return transcript?.trim();
      } else {
        developer.log(
          'Sarvam STT failed: ${response.statusCode} - ${response.body}',
          name: 'SarvamAIService',
        );
        return null;
      }
    } catch (e, st) {
      developer.log(
        'Sarvam STT error: $e',
        error: e,
        stackTrace: st,
        name: 'SarvamAIService',
      );
      return null;
    }
  }

  /// Synthesizes spoken audio from text using Sarvam AI Bulbul model
  Future<List<int>?> textToSpeech({
    required String text,
    String languageCode = 'HI',
    String speaker = 'meera',
  }) async {
    final apiKey = ApiConstants.sarvamApiKey.trim();
    if (apiKey.isEmpty) {
      developer.log(
        'Sarvam API key is not set. Skipping Sarvam TTS.',
        name: 'SarvamAIService',
      );
      return null;
    }

    try {
      final langTag = mapLanguageToSarvamCode(languageCode);
      final uri = Uri.parse(ApiConstants.sarvamTtsEndpoint);

      // Clean text by stripping excess markdown formatting
      final cleanText = text
          .replaceAll(RegExp(r'\*\*|__|[\*#_`]'), '')
          .replaceAll(RegExp(r'\n+'), ' ')
          .trim();

      if (cleanText.isEmpty) return null;

      // Limit length if necessary for single-shot utterance
      final trimmedText = cleanText.length > 500 ? cleanText.substring(0, 500) : cleanText;

      final body = jsonEncode({
        'inputs': [trimmedText],
        'target_language_code': langTag,
        'speaker': speaker,
        'pitch': 0,
        'pace': 1.0,
        'loudness': 1.5,
        'speech_sample_rate': 8000,
        'enable_preprocessing': true,
        'model': 'bulbul:v1',
      });

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'api-subscription-key': apiKey,
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final audios = data['audios'] as List?;
        if (audios != null && audios.isNotEmpty) {
          final base64Audio = audios[0] as String;
          return base64Decode(base64Audio);
        }
      } else {
        developer.log(
          'Sarvam TTS error: ${response.statusCode} - ${response.body}',
          name: 'SarvamAIService',
        );
      }
      return null;
    } catch (e, st) {
      developer.log(
        'Sarvam TTS exception: $e',
        error: e,
        stackTrace: st,
        name: 'SarvamAIService',
      );
      return null;
    }
  }
}
