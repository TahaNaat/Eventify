import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// ChatService for OpenRouter AI integration.
/// 
/// OpenRouter provides access to multiple LLM models through a unified API.
/// Get your API key from: https://openrouter.ai/keys
class ChatService {
  ChatService._internal();

  static final ChatService instance = ChatService._internal();

  /// Your OpenRouter API key - replace with real key for production
  /// For testing, you can use a placeholder or get a free key from openrouter.ai
  String apiKey = 'YOUR_OPENROUTER_API_KEY';

  /// Base URL for OpenRouter API
  static const String baseUrl = 'https://openrouter.ai/api/v1';

  /// Default model to use (free models: google/gemma-2-9b-it:free, meta-llama/llama-3.2-3b-instruct:free)
  String model = 'meta-llama/llama-3.2-3b-instruct:free';

  /// System prompt for the chatbot
  String systemPrompt = '''You are an AI assistant for Eventify, an event management platform. 
You help users discover events, learn about venues, purchase tickets, and answer questions about the app.
Be friendly, helpful, and concise. If users ask about specific events or venues, provide relevant information.
If you don't have specific information, guide them to the appropriate section of the app.''';

  /// Set the API key (call this from main.dart or settings)
  void setApiKey(String key) {
    apiKey = key;
  }

  /// Send a message to the chatbot and get a response
  Future<String> sendMessage(String userMessage, {List<Map<String, String>>? conversationHistory}) async {
    if (apiKey == 'YOUR_OPENROUTER_API_KEY') {
      // Mock response for testing without API key
      await Future.delayed(const Duration(seconds: 1));
      return _getMockResponse(userMessage);
    }

    try {
      final messages = <Map<String, String>>[
        {'role': 'system', 'content': systemPrompt},
      ];

      // Add conversation history if provided
      if (conversationHistory != null) {
        messages.addAll(conversationHistory);
      }

      // Add current user message
      messages.add({'role': 'user', 'content': userMessage});

      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://eventify.app', // Optional: your app URL
          'X-Title': 'Eventify', // Optional: your app name
        },
        body: jsonEncode({
          'model': model,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 500,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'] as String;
        return content.trim();
      } else {
        return 'Sorry, I encountered an error (${response.statusCode}). Please try again.';
      }
    } catch (e) {
      return 'Sorry, I\'m having trouble connecting right now. Error: ${e.toString()}';
    }
  }

  /// Mock response for testing without API key
  String _getMockResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();

    if (lowerMessage.contains('event') || lowerMessage.contains('concert') || lowerMessage.contains('show')) {
      return 'I can help you find events! Tap "Browse Events" to see upcoming concerts, conferences, and more. You can filter by category, date, and location.';
    } else if (lowerMessage.contains('ticket') || lowerMessage.contains('buy') || lowerMessage.contains('purchase')) {
      return 'To purchase tickets, browse events and tap on any event you\'re interested in. You\'ll see ticket prices and can complete your purchase using Stripe or other payment methods.';
    } else if (lowerMessage.contains('venue') || lowerMessage.contains('location') || lowerMessage.contains('place')) {
      return 'Check out our Venues section to explore available locations. Each venue has details about capacity, amenities, and upcoming events.';
    } else if (lowerMessage.contains('profile') || lowerMessage.contains('account')) {
      return 'You can manage your profile by tapping the user icon. Update your info, view your tickets, and see your event history.';
    } else if (lowerMessage.contains('help') || lowerMessage.contains('how')) {
      return 'I\'m here to help! You can ask me about:\n• Finding events\n• Buying tickets\n• Venue information\n• Managing your profile\n\nWhat would you like to know?';
    } else {
      return 'Thanks for your message! I\'m the Eventify assistant. I can help you discover events, buy tickets, and navigate the app. What would you like to know?';
    }
  }

  /// Stream responses for real-time typing effect (optional advanced feature)
  Stream<String> sendMessageStream(String userMessage, {List<Map<String, String>>? conversationHistory}) async* {
    if (apiKey == 'YOUR_OPENROUTER_API_KEY') {
      // Mock streaming for testing
      final response = _getMockResponse(userMessage);
      for (int i = 0; i < response.length; i += 5) {
        await Future.delayed(const Duration(milliseconds: 50));
        yield response.substring(0, i + 5 > response.length ? response.length : i + 5);
      }
      return;
    }

    // Real streaming implementation would use OpenRouter's streaming endpoint
    // For now, just yield the complete response
    final response = await sendMessage(userMessage, conversationHistory: conversationHistory);
    yield response;
  }
}
