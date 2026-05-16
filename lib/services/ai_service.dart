import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/chat_message.dart';
import '../models/service_request_model.dart';

class AiService {
  final Dio _dio;

  AiService()
      : _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  /// Builds the Gemini request body with system prompt + conversation history
  /// + the new user message.
  Map<String, dynamic> _buildRequestBody(
    String userMessage,
    List<ChatMessage> history,
  ) {
    // Convert past chat turns into Gemini's `contents` format.
    // We skip processing/placeholder messages and prefix with system context
    // on the first turn.
    final List<Map<String, dynamic>> contents = [];

    // Add conversation history (skip typing-indicator placeholders)
    for (final msg in history) {
      if (msg.isProcessing) continue;
      contents.add({
        'role': msg.isUser ? 'user' : 'model',
        'parts': [
          {'text': msg.text}
        ],
      });
    }

    // Append the new user message
    contents.add({
      'role': 'user',
      'parts': [
        {'text': userMessage}
      ],
    });

    return {
      'system_instruction': {
        'parts': [
          {'text': ApiConfig.systemPrompt}
        ]
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.2,
        'maxOutputTokens': 512,
        'responseMimeType': 'application/json',
      },
    };
  }

  /// Calls Gemini and returns a structured [ServiceRequest].
  Future<ServiceRequest> callGemini(
    String userMessage,
    List<ChatMessage> history,
  ) async {
    if (ApiConfig.geminiApiKey == 'YOUR_GEMINI_API_KEY') {
      // Developer convenience: return a canned response when no key set
      return _mockFallback(userMessage);
    }

    try {
      final response = await _dio.post(
        ApiConfig.geminiEndpoint,
        data: _buildRequestBody(userMessage, history),
      );

      final data = response.data as Map<String, dynamic>;

      // Extract the text from the first candidate
      final rawText = (data['candidates'] as List?)
              ?.firstOrNull?['content']?['parts']
              ?.firstOrNull?['text'] as String? ??
          '';

      return _parseGeminiText(rawText);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final errorBody = e.response?.data?.toString() ?? '';

      String friendlyMsg;
      if (statusCode == 400) {
        friendlyMsg =
            'Invalid request to AI service. Please check your API key.';
      } else if (statusCode == 429) {
        friendlyMsg =
            'Too many requests. Please wait a moment and try again.';
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        friendlyMsg =
            'Connection timed out. Please check your internet and try again.';
      } else {
        friendlyMsg =
            'AI service error ($statusCode). $errorBody';
      }

      return ServiceRequest.fallback(friendlyMsg);
    } catch (e) {
      return ServiceRequest.fallback(
          'Unexpected error: ${e.toString()}');
    }
  }

  /// Strips markdown fences (if Gemini ignores responseMimeType) and
  /// decodes the JSON into a [ServiceRequest].
  ServiceRequest _parseGeminiText(String raw) {
    if (raw.trim().isEmpty) {
      return ServiceRequest.fallback('');
    }

    // Strip ```json ... ``` fences just in case
    String cleaned = raw.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned
          .replaceFirst(RegExp(r'^```[a-z]*\n?'), '')
          .replaceFirst(RegExp(r'\n?```$'), '')
          .trim();
    }

    try {
      final json = jsonDecode(cleaned) as Map<String, dynamic>;
      return ServiceRequest.fromJson(json);
    } catch (_) {
      // JSON parse failed — surface the raw text as a fallback message
      return ServiceRequest.fallback(raw);
    }
  }

  /// Returns a smart mock [ServiceRequest] when no API key is configured,
  /// so development works without a real key.
  ServiceRequest _mockFallback(String userMessage) {
    final lower = userMessage.toLowerCase();

    String? serviceType;
    double confidence = 0.45;
    bool understood = false;

    if (lower.contains('ac') || lower.contains('cooling') ||
        lower.contains('air condition')) {
      serviceType = 'AC Technician';
      confidence = 0.88;
      understood = true;
    } else if (lower.contains('plumb') || lower.contains('leak') ||
        lower.contains('pipe') || lower.contains('water')) {
      serviceType = 'Plumber';
      confidence = 0.91;
      understood = true;
    } else if (lower.contains('electric') || lower.contains('wiring') ||
        lower.contains('light') || lower.contains('switch')) {
      serviceType = 'Electrician';
      confidence = 0.89;
      understood = true;
    } else if (lower.contains('tutor') || lower.contains('teacher') ||
        lower.contains('study') || lower.contains('math') ||
        lower.contains('english')) {
      serviceType = 'Home Tutor';
      confidence = 0.87;
      understood = true;
    } else if (lower.contains('beauty') || lower.contains('salon') ||
        lower.contains('makeup') || lower.contains('hair')) {
      serviceType = 'Beautician';
      confidence = 0.86;
      understood = true;
    } else if (lower.contains('carpen') || lower.contains('wood') ||
        lower.contains('furniture')) {
      serviceType = 'Carpenter';
      confidence = 0.84;
      understood = true;
    } else if (lower.contains('paint') || lower.contains('wall')) {
      serviceType = 'Painter';
      confidence = 0.85;
      understood = true;
    } else if (lower.contains('mechanic') || lower.contains('car') ||
        lower.contains('vehicle')) {
      serviceType = 'Mechanic';
      confidence = 0.83;
      understood = true;
    }

    // Extract a rough city from the message
    String? location;
    if (lower.contains('islamabad') || lower.contains('isb')) {
      location = 'Islamabad';
    } else if (lower.contains('lahore') || lower.contains('lhr')) {
      location = 'Lahore';
    } else if (lower.contains('karachi') || lower.contains('khi')) {
      location = 'Karachi';
    }

    if (understood && location == null) {
      // Service identified but no location — ask for it
      return ServiceRequest(
        understood: false,
        serviceType: serviceType,
        confidenceScore: 0.65,
        language: 'english',
        userFriendlyMessage:
            'Great! I can find a $serviceType for you 👍\nWhich city are you in? (Islamabad / Lahore / Karachi)',
        clarificationNeeded: 'location',
      );
    }

    if (understood) {
      return ServiceRequest(
        understood: true,
        serviceType: serviceType,
        location: location,
        urgency: lower.contains('urgent') || lower.contains('emergency')
            ? 'high'
            : 'medium',
        confidenceScore: confidence,
        language: 'english',
        userFriendlyMessage:
            'Perfect! I\'m finding the best $serviceType providers in $location for you. Here are the top matches 🔍',
      );
    }

    return ServiceRequest(
      understood: false,
      confidenceScore: confidence,
      language: 'english',
      userFriendlyMessage:
          'I didn\'t quite catch that 🤔 Could you tell me:\n• What service do you need?\n• Which city are you in?\n\nExample: "I need a plumber in Islamabad"',
      clarificationNeeded: 'serviceType',
    );
  }
}

/// Singleton provider — lazily created, shared across the app.
final aiService = AiService();
