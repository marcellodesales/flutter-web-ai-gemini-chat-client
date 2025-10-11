# Gemini Chat - Simple Flutter AI Chat App

A minimal Flutter chat application using `flutter_ai_toolkit` with Google Gemini AI via API key.

## Quick Setup (2 minutes)

### 1. Get Your API Key

Visit [Google AI Studio](https://aistudio.google.com/apikey) and create an API key.

### 2. Add API Key to Code

Open [lib/main.dart:8](lib/main.dart#L8) and replace `'YOUR_API_KEY_HERE'` with your actual API key:

```dart
const String apiKey = 'AIzaSyC...';  // Your API key here
```

### 3. Run the App

```bash
# For macOS
flutter run -d macos

# For web
flutter run -d chrome

# For iOS
flutter run -d ios

# For Android
flutter run -d android
```

That's it! Start chatting with Gemini AI.

## Architecture

```
┌─────────────────────────────┐
│   main.dart                 │
│   ├─ MyApp                  │
│   └─ ChatPage               │
│       └─ LlmChatView        │
└─────────────┬───────────────┘
              │
┌─────────────▼───────────────┐
│   gemini_provider.dart      │
│   └─ GeminiProvider         │
│       (custom LlmProvider)  │
└─────────────┬───────────────┘
              │
┌─────────────▼───────────────┐
│   google_generative_ai      │
│   └─ GenerativeModel        │
│       (Gemini 2.0 Flash)    │
└─────────────────────────────┘
```

## Files Overview

- **[lib/main.dart](lib/main.dart)** - Main app entry point, contains API key
- **[lib/gemini_provider.dart](lib/gemini_provider.dart)** - Custom LLM provider that wraps Google Gemini AI
- **[pubspec.yaml](pubspec.yaml)** - Dependencies configuration

## Customization

### Change the Model

Edit [lib/main.dart:37](lib/main.dart#L37):

```dart
final model = GenerativeModel(
  model: 'gemini-1.5-pro',  // Change model here
  apiKey: apiKey,
);
```

Available models:
- `gemini-2.0-flash-exp` - Fast, experimental (default)
- `gemini-1.5-pro` - More capable, slower
- `gemini-1.5-flash` - Balanced

### Add System Instructions

```dart
final model = GenerativeModel(
  model: 'gemini-2.0-flash-exp',
  apiKey: apiKey,
  systemInstruction: Content.text('You are a helpful assistant...'),
);
```

### Customize Safety Settings

```dart
final model = GenerativeModel(
  model: 'gemini-2.0-flash-exp',
  apiKey: apiKey,
  safetySettings: [
    SafetySetting(HarmCategory.harassment, HarmBlockThreshold.high),
  ],
);
```

## How It Works

1. **GeminiProvider** ([lib/gemini_provider.dart](lib/gemini_provider.dart))
   - Implements `LlmProvider` interface from `flutter_ai_toolkit`
   - Wraps `google_generative_ai` package
   - Manages chat history and streaming responses

2. **LlmChatView** (from `flutter_ai_toolkit`)
   - Pre-built chat UI with input field, message list, send button
   - Handles streaming responses automatically
   - Supports attachments (images, files)

3. **Direct API Connection**
   - No Firebase required
   - Direct connection to Google AI Studio
   - Simple API key authentication

## Features

- ✅ Real-time streaming responses
- ✅ Multi-turn conversations with history
- ✅ Clean Material Design 3 UI
- ✅ Cross-platform (macOS, iOS, Android, Web)
- ✅ No Firebase/Cloud setup required
- ✅ Simple API key configuration

## Security Note

⚠️ **For production apps:**
- Never commit API keys to version control
- Use environment variables or secure key storage
- Add [lib/main.dart](lib/main.dart) to `.gitignore` or use a config file
- Consider server-side API key management

Example `.env` approach:
```dart
// Use flutter_dotenv or similar
const String apiKey = String.fromEnvironment('GEMINI_API_KEY');
```

## Troubleshooting

### "Invalid API key"
- Verify you copied the complete API key from Google AI Studio
- Check for extra spaces or quotes

### "Model not found"
- Check the model name spelling
- Some models may require API access approval

### Web CORS Issues
- Some models may have CORS restrictions on web
- Try running on native platforms (macOS/iOS/Android) first

## Resources

- [Google AI Studio](https://aistudio.google.com/)
- [flutter_ai_toolkit](https://pub.dev/packages/flutter_ai_toolkit)
- [google_generative_ai](https://pub.dev/packages/google_generative_ai)
- [Gemini API Documentation](https://ai.google.dev/docs)
