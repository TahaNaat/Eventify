# AI Chatbot with OpenRouter - Setup Guide

## Overview
The Eventify app now includes an **AI-powered chatbot** on the home screen, integrated with OpenRouter API. The chatbot can help users discover events, learn about venues, purchase tickets, and navigate the app.

## Features Implemented

✅ **Floating Chat Button** - Purple chat bubble on home screen  
✅ **Chat Interface** - Beautiful modal with message history  
✅ **Mock Responses** - Works without API key for testing  
✅ **Real AI Integration** - Ready for OpenRouter API  
✅ **Conversation Context** - Maintains chat history  
✅ **Smooth UX** - Typing indicators, auto-scroll, keyboard handling  

## Quick Start (Mock Mode)

The chatbot works **out of the box** with mock responses for testing:

1. **Run the app:**
   ```powershell
   flutter pub get
   flutter run
   ```

2. **Test the chatbot:**
   - Navigate to the home screen
   - Tap the purple floating chat button (bottom right)
   - Ask questions like:
     - "How do I find events?"
     - "How can I buy tickets?"
     - "Tell me about venues"
     - "Help me with my profile"

3. **Mock responses:**
   The chatbot provides helpful mock responses about Eventify features without requiring an API key.

## Using Real AI (OpenRouter)

To enable real AI responses powered by OpenRouter:

### Step 1: Get an OpenRouter API Key

1. Visit [https://openrouter.ai/keys](https://openrouter.ai/keys)
2. Sign up or log in
3. Create a new API key (free tier available)
4. Copy your API key

### Step 2: Add Your API Key

Open `lib/backend/services/chat_service.dart` and replace the placeholder:

```dart
// Change this line:
String apiKey = 'YOUR_OPENROUTER_API_KEY';

// To:
String apiKey = 'sk-or-v1-YOUR_ACTUAL_KEY_HERE';
```

**Alternatively**, set it dynamically in `lib/main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ... existing initialization ...
  
  // Set OpenRouter API key
  ChatService.instance.setApiKey('sk-or-v1-YOUR_ACTUAL_KEY_HERE');
  
  runApp(const AppStateProvider(child: EventifyApp()));
}
```

### Step 3: Choose Your AI Model

The default model is `meta-llama/llama-3.2-3b-instruct:free` (free tier).

To change the model, edit `lib/backend/services/chat_service.dart`:

```dart
String model = 'meta-llama/llama-3.2-3b-instruct:free';  // Free
// String model = 'openai/gpt-3.5-turbo';                // Paid
// String model = 'anthropic/claude-3-haiku';            // Paid
// String model = 'google/gemma-2-9b-it:free';           // Free alternative
```

**Popular free models:**
- `meta-llama/llama-3.2-3b-instruct:free`
- `google/gemma-2-9b-it:free`
- `microsoft/phi-3-mini-128k-instruct:free`

**Popular paid models:**
- `openai/gpt-4o` - Most capable
- `anthropic/claude-3.5-sonnet` - Great reasoning
- `openai/gpt-3.5-turbo` - Fast and affordable

### Step 4: Test Real AI

1. Restart the app
2. Open the chatbot
3. Ask more complex questions:
   - "What events are happening this weekend?"
   - "Suggest some tech conferences for me"
   - "How does the payment system work?"

## Code Structure

### Files Created

1. **`lib/backend/services/chat_service.dart`**
   - OpenRouter API integration
   - Mock response fallback
   - Conversation history management
   - Configurable models and API keys

2. **`lib/widgets/chat_widget.dart`**
   - Chat UI component
   - Message bubbles
   - Input field
   - Auto-scrolling
   - Loading states

3. **`lib/screens/home_page.dart`** (modified)
   - Added floating action button
   - Modal bottom sheet for chat

4. **`pubspec.yaml`** (modified)
   - Added `http: ^1.1.0` dependency

## Customization

### Change System Prompt

Edit the chatbot's personality in `chat_service.dart`:

```dart
String systemPrompt = '''You are a helpful assistant for Eventify.
You can customize this to match your brand voice and provide
specific instructions about how the AI should respond.''';
```

### Change Chat Button Position

In `home_page.dart`, modify the FloatingActionButton placement:

```dart
floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
```

### Change Colors

Update the chat theme in `chat_widget.dart`:

```dart
// Header gradient
Container(
  decoration: BoxDecoration(
    gradient: AppTheme.primaryGradient,  // Change this
    // ...
  ),
)
```

## API Cost Estimation

**Free tier models:** 0 cost (with daily limits)

**Paid models (approximate):**
- GPT-3.5-turbo: ~$0.001 per 1K tokens (~750 words)
- GPT-4o: ~$0.005-0.015 per 1K tokens
- Claude 3 Haiku: ~$0.00025 per 1K tokens

**Cost per user session (~20 messages):** $0.001 - $0.05 depending on model

## Security Best Practices

⚠️ **Never commit API keys to version control!**

1. **Use environment variables** (recommended):
   ```dart
   const apiKey = String.fromEnvironment('OPENROUTER_API_KEY');
   ```

2. **Use a secrets file** (add to .gitignore):
   ```dart
   // lib/config/secrets.dart (ignored in git)
   class Secrets {
     static const openRouterKey = 'sk-or-v1-...';
   }
   ```

3. **Use a backend proxy** (production):
   - Create a server endpoint that calls OpenRouter
   - App calls your server (no exposed API keys)
   - Implement rate limiting and user auth

## Troubleshooting

### "Sorry, I'm having trouble connecting"
- Check your internet connection
- Verify API key is correct
- Check OpenRouter dashboard for quota/errors

### Chat button not appearing
- Ensure `chat_widget.dart` is imported in `home_page.dart`
- Run `flutter pub get` to install `http` package

### Responses are too slow
- Switch to a faster model (e.g., `gpt-3.5-turbo`)
- Reduce `max_tokens` in `chat_service.dart`

### Mock responses only
- Verify you replaced `YOUR_OPENROUTER_API_KEY` with real key
- Check the API key starts with `sk-or-v1-`

## Testing Checklist

- [ ] Floating chat button appears on home screen
- [ ] Tapping button opens chat modal
- [ ] Can send messages and receive responses
- [ ] Mock mode works without API key
- [ ] Real mode works with valid API key
- [ ] Chat scrolls automatically to latest message
- [ ] Typing indicator shows during AI response
- [ ] Can close chat and reopen (history clears)
- [ ] UI looks good on different screen sizes

## Next Steps

Optional enhancements:
- [ ] Persist chat history (use local storage)
- [ ] Add quick reply suggestions
- [ ] Add voice input/output
- [ ] Show event cards in chat responses
- [ ] Add feedback buttons (👍/👎)
- [ ] Multi-language support
- [ ] Typing animation for AI responses

---

**Happy chatting!** 🤖✨
