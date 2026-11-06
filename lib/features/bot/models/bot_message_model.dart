import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/enums/message_status_type.dart';

class BotMessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderType;
  final String text;
  final String type;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;
  final MessageStatus status;
  final String? replyToMessageId;

  const BotMessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderType,
    required this.text,
    required this.type,
    required this.createdAt,
    this.metadata,
    this.status = MessageStatus.sent,
    this.replyToMessageId,
  });

  factory BotMessageModel.fromMap(Map<String, dynamic> map) {
    final createdAt = map['createdAt'];

    DateTime parsedCreatedAt;

    if (createdAt is Timestamp) {
      parsedCreatedAt = createdAt.toDate();
    } else if (createdAt is DateTime) {
      parsedCreatedAt = createdAt;
    } else if (createdAt is String) {
      parsedCreatedAt = DateTime.parse(createdAt);
    } else if (createdAt is Map) {
      final seconds = createdAt['_seconds'] ?? createdAt['seconds'];
      final nanoseconds = createdAt['_nanoseconds'] ?? createdAt['nanoseconds'] ?? 0;

      if (seconds is! num || nanoseconds is! num) {
        throw const FormatException('Некорректная дата сообщения.');
      }

      parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000 + nanoseconds.toInt() ~/ 1000000, isUtc: true);
    } else {
      throw const FormatException('Не указана дата сообщения.');
    }

    final metadata = map['metadata'];

    return BotMessageModel(
      id: map['id'] as String,
      conversationId: map['conversationId'] as String,
      senderId: map['senderId'] as String,
      senderType: map['senderType'] as String,
      text: map['text'] as String,
      type: map['type'] as String,
      createdAt: parsedCreatedAt,
      metadata: metadata == null ? null : Map<String, dynamic>.from(metadata as Map),
      status: MessageStatus.values.firstWhere((value) => value.name == map['status'], orElse: () => MessageStatus.sent),
      replyToMessageId: map['replyToMessageId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'senderType': senderType,
      'text': text,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
      if (metadata != null) 'metadata': metadata,
      'status': status.name,
      if (replyToMessageId != null) 'replyToMessageId': replyToMessageId,
    };
  }

  BotMessageModel copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderType,
    String? text,
    String? type,
    String? replyToMessageId,
    DateTime? createdAt,
    Map<String, dynamic>? metadata,
    MessageStatus? status,
  }) {
    return BotMessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderType: senderType ?? this.senderType,
      text: text ?? this.text,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
      status: status ?? this.status,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
    );
  }
}
