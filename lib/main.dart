import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'firebase_options.dart';
import 'gemini_cloud_provider.dart';

// Path to system prompt file
const String systemPromptPath = 'prompts/system_prompt.md';

void main() async {
  // Ensure Flutter bindings are initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with generated configuration
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Chat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ChatPage(),
    );
  }
}

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gemini Chat'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: FutureBuilder<String>(
        // Load system prompt from file
        future: rootBundle.loadString(systemPromptPath),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show loading indicator while reading file
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            // Show error if file can't be loaded
            return Center(
              child: Text('Error loading system prompt: ${snapshot.error}'),
            );
          }

          // Create Cloud Provider with system instruction from file
          // API key is securely stored in Secret Manager, never exposed to client
          final systemPrompt = snapshot.data ?? 'You are a helpful AI assistant.';

          return LlmChatView(
            provider: GeminiCloudProvider(systemPrompt: systemPrompt),
          );
        },
      ),
    );
  }
}
