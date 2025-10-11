# Flutter AI Toolkit Chat

A secure, production-ready Flutter chat application using `flutter_ai_toolkit` with Google Gemini AI, deployed via Firebase.

**Live Demo**: https://chat-llm-lightbridge.web.app

## Features

- ✅ Real-time AI chat with Google Gemini 2.0 Flash
- ✅ Secure backend proxy architecture (API key never exposed)
- ✅ Firebase Cloud Functions for API gateway
- ✅ Google Secret Manager for API key storage
- ✅ Cross-platform Flutter web UI
- ✅ System prompts loaded from file
- ✅ Clean Material Design 3 interface
- ✅ Multi-turn conversations with history

## Architecture

```
┌──────────────────────────────────────────────────────────────┐
│                    USER'S BROWSER                            │
│  ┌────────────────────────────────────────────────────────┐  │
│  │  Flutter Web App                                       │  │
│  │  - LlmChatView UI                                      │  │
│  │  - Sends POST to /api/chat (same origin)               │  │
│  └────────────────────────┬───────────────────────────────┘  │
└────────────────────────────┼──────────────────────────────────┘
                             │
                             ▼
┌──────────────────────────────────────────────────────────────┐
│         FIREBASE HOSTING                                     │
│  - Serves Flutter web app                                    │
│  - Proxies /api/chat → Cloud Function (no CORS)              │
└────────────────────────────┬─────────────────────────────────┘
                             │
                             ▼
┌──────────────────────────────────────────────────────────────┐
│         FIREBASE CLOUD FUNCTION (us-central1)                │
│  - Validates requests                                        │
│  - Reads API key from Secret Manager                         │
│  - Calls Gemini API                                          │
└────────────────────────────┬─────────────────────────────────┘
                             │
                             ▼
                     Google Gemini API
```

## Quick Start (Development)

### Prerequisites

- Flutter SDK (3.8+)
- Node.js (18+)
- Firebase CLI (`npm install -g firebase-tools`)
- Google AI Studio API key

### Run Locally

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd flutter_ai_toolkit_chat
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   cd functions && npm install && cd ..
   ```

3. **Set up Firebase** (see [SETUP.md](SETUP.md) for details)
   ```bash
   firebase login
   flutterfire configure --project=your-project-id
   ```

4. **Run locally**
   ```bash
   flutter run -d chrome
   ```

## Deployment

### Option 1: Using Makefile (Recommended)

```bash
# Deploy everything (builds + deploys)
make deploy

# Deploy only functions
make deploy-functions

# Deploy only hosting
make deploy-hosting

# View logs
make logs
```

### Option 2: Manual Deployment

```bash
# Build Flutter web
flutter build web --release

# Deploy to Firebase
firebase deploy --project your-project-id
```

## Project Structure

```
flutter_ai_toolkit_chat/
├── lib/
│   ├── main.dart                      # Main app entry
│   ├── gemini_cloud_provider.dart     # LLM provider using Cloud Function
│   └── services/
│       └── gemini_cloud_function.dart # HTTP client for API calls
├── functions/
│   └── src/
│       └── index.ts                   # Cloud Function (API proxy)
├── prompts/
│   └── system_prompt.md               # AI system instructions
├── firebase.json                      # Firebase configuration
├── Makefile                           # Deployment commands
├── SETUP.md                           # Complete setup guide
└── README.md                          # This file
```

## How It Works

### 1. Client-Side (Flutter)
- **`lib/main.dart`**: Initializes Firebase, loads system prompt from file
- **`lib/gemini_cloud_provider.dart`**: Implements `LlmProvider` interface
- **`lib/services/gemini_cloud_function.dart`**: Makes HTTP POST requests to `/api/chat`

### 2. Firebase Hosting
- Serves the Flutter web app
- Rewrites `/api/chat` requests to Cloud Function (avoids CORS)

### 3. Cloud Function (Node.js/TypeScript)
- Receives requests from client
- Retrieves API key from Secret Manager
- Calls Google Gemini API
- Returns AI responses

### 4. Security
- ✅ API key stored in Google Secret Manager (server-side only)
- ✅ Client never sees the API key
- ✅ No CORS issues (same-origin via hosting rewrite)
- ✅ Rate limiting (max 10 concurrent function instances)

## Configuration

### Customize System Prompt

Edit `prompts/system_prompt.md` to change AI personality/behavior:

```markdown
You are a helpful AI assistant specialized in...
```

### Change Gemini Model

Edit `functions/src/index.ts`:

```typescript
const model = genAI.getGenerativeModel({
  model: "gemini-1.5-pro",  // Change model here
  systemInstruction: systemPrompt || undefined,
});
```

Available models:
- `gemini-2.0-flash-exp` - Fast, experimental (default)
- `gemini-1.5-pro` - More capable, slower
- `gemini-1.5-flash` - Balanced

### Adjust Cost Controls

Edit `functions/src/index.ts`:

```typescript
export const chat = onRequest({
  maxInstances: 10,      // Max concurrent executions
  timeoutSeconds: 120,   // Function timeout
  memory: "512MiB",      // Memory allocation
  // ...
});
```

## Cost Estimates

- **Cloud Functions**: $0-5/month (2M free invocations)
- **Secret Manager**: FREE (1 secret in free tier)
- **Firebase Hosting**: FREE (10GB storage, 360MB/day)
- **Gemini API**: Varies by usage
- **Total**: ~$5-20/month for moderate use

Set up budget alerts: [Google Cloud Console](https://console.cloud.google.com) → Billing → Budgets & alerts

## Troubleshooting

### CORS Errors
✅ **Fixed**: Using Firebase Hosting rewrites eliminates CORS issues.

### 403 Forbidden
- Ensure function is using `onRequest` (not `onCall`)
- Redeploy: `make deploy-functions`

### API Key Not Configured
```bash
firebase functions:secrets:get GEMINI_API_KEY --project your-project-id
```

### Function Logs
```bash
make logs
# or
firebase functions:log --project your-project-id
```

## Documentation

- **[SETUP.md](SETUP.md)** - Complete Firebase setup guide (start here!)
- **[CLAUDE.md](CLAUDE.md)** - Detailed project architecture and development notes
- **[Makefile](Makefile)** - Available deployment commands

## Resources

- [Live Demo](https://chat-llm-lightbridge.web.app)
- [Flutter AI Toolkit](https://pub.dev/packages/flutter_ai_toolkit)
- [Firebase Cloud Functions](https://firebase.google.com/docs/functions)
- [Google Gemini API](https://ai.google.dev/docs)
- [Firebase Hosting](https://firebase.google.com/docs/hosting)

## License

MIT License - Feel free to use for your own projects!

---

**Need Help?** Check [SETUP.md](SETUP.md) for step-by-step Firebase setup instructions.
