import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service class for calling the Cloud Function via Firebase Hosting proxy
class GeminiCloudFunction {
  /// Sends a message to the Gemini AI via Cloud Function (proxied through Hosting)
  ///
  /// Parameters:
  /// - [prompt]: The user's message to send
  /// - [history]: Previous conversation messages (list of {role, text} maps)
  /// - [systemPrompt]: Optional system instruction for the AI
  ///
  /// Returns the AI's response text
  /// Throws an exception if the HTTP request fails
  Future<String> sendMessage({
    required String prompt,
    required List<Map<String, String>> history,
    String? systemPrompt,
  }) async {
    try {
      // Call the proxied endpoint (rewrites to Cloud Function)
      // This avoids CORS issues by using the same origin
      final response = await http.post(
        Uri.parse('/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'prompt': prompt,
          'history': history,
          'systemPrompt': systemPrompt,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          return data['response'] as String;
        } else {
          throw Exception(data['error'] ?? 'Unknown error from Cloud Function');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to call Cloud Function: $e');
    }
  }
}
