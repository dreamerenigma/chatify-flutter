import 'ai_message_model.dart';

class AiSendMessageResponse {
  final AiMessageModel userMessage;
  final AiMessageModel assistantMessage;

  const AiSendMessageResponse({
    required this.userMessage,
    required this.assistantMessage,
  });

  factory AiSendMessageResponse.fromJson(Map<String, dynamic> json) {
    return AiSendMessageResponse(
      userMessage: AiMessageModel.fromJson(json['userMessage'] as Map<String, dynamic>),
      assistantMessage: AiMessageModel.fromJson(json['assistantMessage'] as Map<String, dynamic>),
    );
  }
}
