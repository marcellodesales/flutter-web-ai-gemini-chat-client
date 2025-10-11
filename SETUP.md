# Firebase Setup Guide

This guide helps you set up Firebase for this Flutter AI chat application.

## Prerequisites

1. **Node.js** (v18 or later) - for Cloud Functions
2. **Flutter SDK** (v3.8 or later)
3. **Firebase CLI** - Install with:
   ```bash
   npm install -g firebase-tools
   ```
4. **Google AI Studio API Key** - Get one at https://aistudio.google.com/

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **Add project**
3. Enter project name (e.g., `my-chat-app`)
4. Disable Google Analytics (optional)
5. Click **Create project**

## Step 2: Upgrade to Blaze Plan

Cloud Functions require the Blaze (pay-as-you-go) plan:

1. In Firebase Console, go to **Project Settings** (gear icon)
2. Select **Usage and billing** tab
3. Click **Modify plan**
4. Select **Blaze** plan
5. Add billing information

**Note**: Blaze plan has a generous free tier. Expected cost: $5-20/month.

## Step 3: Login to Firebase CLI

```bash
firebase login
```

This opens a browser for authentication.

## Step 4: Update Project ID

Replace `chat-llm-lightbridge` with your project ID:

1. In **Makefile**, update:
   ```makefile
   PROJECT = your-project-id
   ```

2. In **firebase.json**, update:
   ```json
   "projectId": "your-project-id"
   ```

## Step 5: Store Gemini API Key in Secret Manager

```bash
firebase functions:secrets:set GEMINI_API_KEY --project your-project-id
```

When prompted, paste your Google AI Studio API key.

Verify the secret:
```bash
firebase functions:secrets:get GEMINI_API_KEY --project your-project-id
```

## Step 6: Install Dependencies

### Cloud Functions
```bash
cd functions
npm install
cd ..
```

### Flutter
```bash
flutter pub get
```

## Step 7: Configure Firebase for Flutter Web

```bash
flutterfire configure --project=your-project-id
```

When prompted:
- Select **web** platform only
- Allow creating a new Firebase web app

This generates `lib/firebase_options.dart`.

## Step 8: Initialize Firebase Hosting

```bash
firebase init hosting --project your-project-id
```

Answer the prompts:
- **Public directory**: `build/web`
- **Single-page app**: `y`
- **Automatic builds**: `n`
- **Overwrite index.html**: `n` (if asked)

## Step 9: Deploy Everything

Use the Makefile for easy deployment:

```bash
make deploy
```

This will:
1. Build Flutter web app
2. Deploy Cloud Functions
3. Deploy Firebase Hosting

**Or deploy manually**:
```bash
# Build Flutter
flutter build web --release

# Deploy to Firebase
firebase deploy --project your-project-id
```

## Step 10: Test Your App

1. Open the hosting URL shown after deployment:
   ```
   Hosting URL: https://your-project-id.web.app
   ```

2. Try sending a chat message

3. Check logs if issues occur:
   ```bash
   make logs
   ```

## Troubleshooting

### Issue: "API key not configured"
**Solution**: Ensure you ran Step 5 correctly. Check secret exists:
```bash
firebase functions:secrets:get GEMINI_API_KEY --project your-project-id
```

### Issue: Cloud Function deployment fails
**Solution**: Verify you're on Blaze plan and billing is enabled.

### Issue: 403 Forbidden errors
**Solution**: Delete and redeploy the function:
```bash
firebase functions:delete chat --project your-project-id
firebase deploy --only functions --project your-project-id
```

### Issue: CORS errors
**Solution**: Verify `firebase.json` has the hosting rewrite rule:
```json
"rewrites": [
  {
    "source": "/api/chat",
    "function": {
      "functionId": "chat",
      "region": "us-central1"
    }
  }
]
```

## Quick Commands

After setup, use these Makefile commands:

```bash
make build              # Build Flutter web
make deploy             # Deploy everything
make deploy-functions   # Deploy functions only
make deploy-hosting     # Deploy hosting only
make logs               # View function logs
make clean              # Clean build artifacts
```


## Security Notes

-  API key is stored in Secret Manager (server-side only)
-  Client code never sees the API key
-  Cloud Function proxied through Firebase Hosting (no CORS issues)
-  Rate limiting via `maxInstances: 10` in function config

## Cost Monitoring

Monitor usage at:
- **Firebase Console**: https://console.firebase.google.com/project/your-project-id
- **Google Cloud Console**: https://console.cloud.google.com/?project=your-project-id

Set up budget alerts:
1. Go to Google Cloud Console � Billing � Budgets & alerts
2. Create budget (e.g., $20/month threshold)

## Next Steps

- Customize `prompts/system_prompt.md` for your use case
- Add Firebase Authentication for user management
- Implement conversation history persistence
- Add rate limiting per user

---

For detailed architecture and development notes, see [CLAUDE.md](CLAUDE.md).
