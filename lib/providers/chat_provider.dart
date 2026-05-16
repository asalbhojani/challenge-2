import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message.dart';
import '../models/service_request_model.dart';
import '../services/ai_service.dart';

// ── Last parsed ServiceRequest (null until AI responds with understood=true) ──
final lastServiceRequestProvider =
    NotifierProvider<_ServiceRequestNotifier, ServiceRequest?>(
        _ServiceRequestNotifier.new);

class _ServiceRequestNotifier extends Notifier<ServiceRequest?> {
  @override
  ServiceRequest? build() => null;

  void set(ServiceRequest? request) => state = request;
}

// ── Chat messages ─────────────────────────────────────────────────────────────
final chatProvider =
    NotifierProvider<ChatNotifier, List<ChatMessage>>(ChatNotifier.new);

class ChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() {
    return [
      ChatMessage(
        id: _id(),
        text:
            'Hello! I am WorkLink AI 👋\nTell me what service you need and your city — I\'ll find the best professionals for you!\n\nنمونہ: "مجھے اسلام آباد میں AC ٹیکنیشن چاہیے"',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ];
  }

  // ── Public API ──────────────────────────────────────────────────────────────

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // 1. Append user message
    final userMsg = ChatMessage(
      id: _id(),
      text: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );

    // 2. Append typing indicator placeholder
    final processingId = '${_id()}_processing';
    final processingMsg = ChatMessage(
      id: processingId,
      text: '',
      isUser: false,
      timestamp: DateTime.now(),
      isProcessing: true,
    );

    state = [...state, userMsg, processingMsg];

    // 3. Call real Gemini AI (or smart mock if no key set)
    final request = await aiService.callGemini(text.trim(), state);

    // 4. Store the ServiceRequest so the screen can react
    ref.read(lastServiceRequestProvider.notifier).set(request);

    // 5. Replace typing indicator with the AI reply
    final aiMsg = ChatMessage(
      id: processingId,
      text: request.userFriendlyMessage,
      isUser: false,
      timestamp: DateTime.now(),
      confidenceScore:
          request.understood ? null : request.confidenceScore,
    );

    state = [
      ...state.where((m) => m.id != processingId),
      aiMsg,
    ];

    // 6. If understood, append a small system note so the user knows
    //    what is happening next
    if (request.understood) {
      final navHint = ChatMessage(
        id: '${_id()}_hint',
        text:
            '✅ Found ${request.serviceType} providers${request.location != null ? " in ${request.location}" : ""}. Switching to providers list…',
        isUser: false,
        timestamp: DateTime.now(),
      );
      // Small delay so user reads the AI reply first
      await Future.delayed(const Duration(milliseconds: 600));
      state = [...state, navHint];
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  static String _id() =>
      DateTime.now().microsecondsSinceEpoch.toString();
}
