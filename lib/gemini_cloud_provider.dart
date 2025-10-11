import 'package:flutter/foundation.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'services/gemini_cloud_function.dart';

/// LLM provider that uses Firebase Cloud Function as a secure proxy to Gemini AI.
///
/// Instead of calling Gemini API directly (which would expose the API key),
/// this provider calls a Firebase Cloud Function that handles the API call server-side.
/// The API key is stored securely in Google Secret Manager and never exposed to clients.
class GeminiCloudProvider extends LlmProvider with ChangeNotifier {
  GeminiCloudProvider({
    required String systemPrompt,
    Iterable<ChatMessage>? history,
  })  : _systemPrompt = systemPrompt,
        _history = List<ChatMessage>.from(history ?? []);

  /// Service for calling the Cloud Function
  final GeminiCloudFunction _cloudFunction = GeminiCloudFunction();

  /// System instruction for the AI (defines personality/behavior)
  final String _systemPrompt;

  /// List storing all chat messages (user + AI responses)
  final List<ChatMessage> _history;

  /// Generates a one-off response without using chat history
  @override
  Stream<String> generateStream(
    String prompt, {
    Iterable<Attachment> attachments = const [],
  }) async* {
    // Note: Attachments not yet supported by Cloud Function
    if (attachments.isNotEmpty) {
      throw UnsupportedError('Attachments not yet supported with Cloud Function provider');
    }

    try {
      // Call Cloud Function (no history for one-off queries)
      final response = await _cloudFunction.sendMessage(
        prompt: prompt,
        history: [],
        systemPrompt: _systemPrompt,
      );

      // Yield the complete response
      yield response;
    } catch (e) {
      // Yield error message to display in UI
      yield 'Error: $e';
    }
  }

  /// Sends a message as part of an ongoing conversation (uses history)
  @override
  Stream<String> sendMessageStream(
    String prompt, {
    Iterable<Attachment> attachments = const [],
  }) async* {
    // Note: Attachments not yet supported by Cloud Function
    if (attachments.isNotEmpty) {
      throw UnsupportedError('Attachments not yet supported with Cloud Function provider');
    }

    // 1. Add user's message to history
    final userMessage = ChatMessage.user(prompt, attachments);
    // 2. Create empty LLM message (will be filled with response)
    final llmMessage = ChatMessage.llm();
    // 3. Add both to history immediately (UI shows them right away)
    _history.addAll([userMessage, llmMessage]);

    try {
      // 4. Convert history to format expected by Cloud Function
      final historyForApi = _convertHistoryForApi(_history);

      // 5. Call Cloud Function with conversation history
      final response = await _cloudFunction.sendMessage(
        prompt: prompt,
        history: historyForApi,
        systemPrompt: _systemPrompt,
      );

      // 6. Append response to LLM message and yield it
      // Note: Current Cloud Function returns full response (not streaming)
      // In future, this could be enhanced to stream token by token
      llmMessage.append(response);
      yield response;
    } catch (e) {
      // Handle errors gracefully
      final errorMsg = 'Error calling Cloud Function: $e';
      llmMessage.append(errorMsg);
      yield errorMsg;
    }

    // 7. Notify listeners that history changed
    notifyListeners();
  }

  /// Helper: Converts chat history to format expected by Cloud Function
  /// Returns list of {role: 'user'|'model', text: '...'} maps
  List<Map<String, String>> _convertHistoryForApi(List<ChatMessage> messages) {
    return messages.map((msg) {
      return {
        'role': msg.origin == MessageOrigin.user ? 'user' : 'model',
        'text': msg.text ?? '',
      };
    }).toList();
  }

  /// Getter: Returns current chat history
  @override
  Iterable<ChatMessage> get history => _history;

  /// Setter: Replaces entire chat history
  @override
  set history(Iterable<ChatMessage> history) {
    _history.clear();
    _history.addAll(history);
    notifyListeners();
  }
}
