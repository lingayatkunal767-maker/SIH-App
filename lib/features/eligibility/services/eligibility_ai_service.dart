import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sih_app/core/constants/api_constants.dart';
import 'package:sih_app/core/services/supabase_service.dart';

class EligibilityAIService {
  Future<Map<String, dynamic>?> analyzeEligibility() async {
    try {
      final student = await SupabaseService.fetchStudent();
      if (student == null) return null;

      final prompt = """
      You are the Ministry of Tribal Affairs Eligibility AI Engine.
      Analyze the following student profile and determine eligibility for MoTA tribal schemes.
      Student Details:
      Name: ${student.fullName}
      Tribe/Community: ${student.tribeCommunity}
      Annual Income: ₹${student.annualIncome ?? 0}
      Degree/Class: ${student.currentClassOrDegree}
      Disability: ${student.disabilityStatus}
      Academic Records: ${student.academicDetails ?? 'No previous records synced'}

      The available schemes are:
      - Post-Matric Scholarship (ST) (requires Income <= 2.5L)
      - Pre-Matric Scholarship (ST) (requires Class 9/10, Income <= 2.5L)
      - Top Class Education (ST) (requires Income <= 8L)
      - National Fellowship (NFST) (requires Research scholar, M.Phil/Ph.D)
      - National Overseas Scholarship (NOS) (requires studying abroad)

      Categorize the schemes into exactly three lists: 'highly_potential', 'needs_verification', and 'not_applicable'.
      For 'highly_potential', return schemes they perfectly match.
      For 'needs_verification', return schemes they might match but need more info.
      For 'not_applicable', return schemes they definitely don't match.

      Return ONLY a raw JSON object with this exact structure (NO markdown code blocks, NO backticks):
      {
        "highly_potential": [
          { "title": "Scheme Name", "subtitle": "Target Audience", "reason": "Why they match" }
        ],
        "needs_verification": [
          { "title": "Scheme Name", "subtitle": "Target Audience", "reason": "Why it needs verification" }
        ],
        "not_applicable": [
          { "title": "Scheme Name", "subtitle": "Target Audience", "reason": "Why they do not match" }
        ]
      }
      """;

      final url = Uri.parse(ApiConstants.geminiEndpoint);
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [{'text': prompt}]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'responseMimeType': 'application/json'
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        if (text != null) {
          return jsonDecode(text) as Map<String, dynamic>;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Eligibility AI Error: $e');
      return null;
    }
  }
}
