
class AiConversationModel {
  final String id;
  final String userId;
  final String assistantId;
  final String? title;
  final String? lastMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int messagesCount;
  final bool isArchived;

  const AiConversationModel({
    required this.id,
    required this.userId,
    required this.assistantId,
    this.title,
    this.lastMessage,
    required this.createdAt,
    required this.updatedAt,
    this.messagesCount = 0,
    this.isArchived = false,
  });

  factory AiConversationModel.fromJson(Map<String, dynamic> json) {
    final metadata = json['metadata'] is Map ? Map<String, dynamic>.from(json['metadata'] as Map) : <String, dynamic>{};
    final messages = json['messages'] as List<dynamic>?;
    final status = json['status']?.toString().toUpperCase();

    return AiConversationModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      assistantId: json['assistantId'] as String? ?? metadata['assistantId'] as String? ?? '',
      title: json['title'] as String?,
      lastMessage: json['lastMessage'] as String?,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      messagesCount: (json['messagesCount'] as num?)?.toInt() ?? (messages?.length ?? 0),
      isArchived: json['isArchived'] as bool? ?? status == 'ARCHIVED',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'assistantId': assistantId,
      'title': title,
      'lastMessage': lastMessage,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'messagesCount': messagesCount,
      'isArchived': isArchived,
    };
  }

  AiConversationModel copyWith({
    String? id,
    String? userId,
    String? assistantId,
    String? title,
    String? lastMessage,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? messagesCount,
    bool? isArchived,
  }) {
    return AiConversationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      assistantId: assistantId ?? this.assistantId,
      title: title ?? this.title,
      lastMessage: lastMessage ?? this.lastMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messagesCount: messagesCount ?? this.messagesCount,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
