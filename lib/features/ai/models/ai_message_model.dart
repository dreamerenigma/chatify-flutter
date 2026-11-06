import '../enums/ai_message_role.dart';
import '../enums/ai_message_status.dart';

class AiMessageModel {
  final String id;
  final String conversationId;
  final AiMessageRole role;
  final AiMessageStatus status;
  final String content;
  final String? model;
  final String? provider;
  final int? promptTokens;
  final int? completionTokens;
  final Map<String, dynamic>? metadata;
  final String? error;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AiMessageModel({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.status,
    required this.content,
    this.model,
    this.provider,
    this.promptTokens,
    this.completionTokens,
    this.metadata,
    this.error,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AiMessageModel.fromJson(Map<String, dynamic> json) {
    return AiMessageModel(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      role: AiMessageRole.fromString(json['role'] as String?),
      status: AiMessageStatus.fromString(json['status'] as String?),
      content: json['content'] as String? ?? '',
      model: json['model'] as String?,
      provider: json['provider'] as String?,
      promptTokens: (json['promptTokens'] as num?)?.toInt(),
      completionTokens: (json['completionTokens'] as num?)?.toInt(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      error: json['error'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'role': role.toJson(),
      'status': status.toJson(),
      'content': content,
      'model': model,
      'provider': provider,
      'promptTokens': promptTokens,
      'completionTokens': completionTokens,
      'metadata': metadata,
      'error': error,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isUser => role == AiMessageRole.user;
  bool get isAssistant => role == AiMessageRole.assistant;
  bool get isSystem => role == AiMessageRole.system;
  bool get isTool => role == AiMessageRole.tool;
  bool get isLoading => status.isLoading;
  bool get isCompleted => status == AiMessageStatus.completed;
  bool get isFailed => status == AiMessageStatus.failed;
}
