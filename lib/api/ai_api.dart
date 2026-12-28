import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../config/config.dart';
import '../features/ai/models/ai_conversation_model.dart';
import '../features/ai/models/ai_message_model.dart';
import '../features/ai/models/ai_send_message_response.dart';
import '../features/ai/models/system_ai_model.dart';
import 'ai_http_client.dart';

class AIApi {
  /// -- HTTP-клиент, который автоматически добавляет Firebase ID Token.
  static final http.Client _client = AiHttpClient();

  /// -- Формирует полный URL для обращения к backend.
  static Uri _uri(String path) {
    final normalizedBaseUrl = Config.baseUrl.replaceFirst(RegExp(r'/+$'), '');

    return Uri.parse('$normalizedBaseUrl$path');
  }

  /// -- .
  static dynamic _decodeResponse(http.Response response) {
    final body = utf8.decode(response.bodyBytes);

    dynamic data;

    try {
      data = body.isNotEmpty ? jsonDecode(body) : null;
    } catch (_) {
      throw Exception('Backend вернул некорректный JSON');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data is Map ? data['message']?.toString() ?? 'Ошибка сервера' : 'Ошибка сервера';

      throw Exception('HTTP ${response.statusCode}: $message');
    }

    return data;
  }

  /// -- Создание AI-диалога.
  static Future<AiConversationModel> createConversation({required String title, required String assistantId}) async {
    final response = await _client.post(_uri('/conversations'), body: jsonEncode({ 'title': title, 'assistantId': assistantId }));
    final data = _decodeResponse(response);

    return AiConversationModel.fromJson(data as Map<String, dynamic>);
  }

  /// -- Получение списка диалогов.
  static Future<List<AiConversationModel>> getConversations() async {
    final response = await _client.get(_uri('/conversations'));
    final data = _decodeResponse(response);
    final items = data['items'] as List<dynamic>;

    return items.map((item) => AiConversationModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// -- Получение конкретного диалога.
  static Future<AiConversationModel> getConversation(String id) async {
    final response = await _client.get(_uri('/conversations/$id'));
    final data = _decodeResponse(response);

    return AiConversationModel.fromJson(data as Map<String, dynamic>);
  }

  /// -- Получение истории сообщений.
  static Future<List<AiMessageModel>> getMessages(String conversationId, {int page = 1, int limit = 50}) async {
    final response = await _client.get(_uri('/conversations/$conversationId/messages').replace(queryParameters: { 'page': page.toString(), 'limit': limit.toString() }));
    final data = _decodeResponse(response);
    final items = data['items'] as List<dynamic>;

    return items.map((item) => AiMessageModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// -- Отправка сообщения и получение ответа AI.
  static Future<AiSendMessageResponse> sendMessage(String conversationId, String content) async {
    final response = await _client.post(_uri('/conversations/$conversationId/messages'), body: jsonEncode({ 'content': content }));
    final data = _decodeResponse(response);

    return AiSendMessageResponse.fromJson(data as Map<String, dynamic>);
  }

  /// -- .
  static Future<List<SystemAIModel>> getAssistants() async {
    final response = await _client.get(_uri('/ai-assistants'));

    log('[AI API] Status: ${response.statusCode}');
    log('[AI API] URL: ${response.request?.url}');
    log('[AI API] Body: ${utf8.decode(response.bodyBytes)}');

    final data = _decodeResponse(response);

    if (data is! List) {
      throw Exception('Некорректный формат списка AI-ассистентов');
    }

    return data.map((item) => SystemAIModel.fromJson(item as Map<String, dynamic>)).toList();
  }
}
