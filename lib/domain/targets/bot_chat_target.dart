import 'dart:io';
import 'package:chatify/core/enums/chat_target_type.dart';
import '../../api/bot_api.dart';
import '../../features/bot/models/bot_model.dart';
import '../../features/chat/models/mention_data_model.dart';
import 'chat_target.dart';

class BotChatTarget implements ChatTarget {
  final BotModel bot;

  BotChatTarget(this.bot);

  @override
  Future<void> sendText(String text, {String? replyToMessageId, List<MentionDataModel>? mentions}) async {
    await BotApi.sendBotMessage(bot.id, text, mentions: mentions, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendImage(File file, {String? replyToMessageId}) async {
    throw UnsupportedError('Отправка изображения боту пока не реализована.');
  }

  @override
  Future<void> sendImages(List<File> files, {String? caption, String? replyToMessageId}) {
    throw UnsupportedError('Отправка нескольких изображений боту пока не реализована.');
  }

  @override
  Future<void> sendVideo(File file, {String? fileName, String? fileSize, int? videoDuration, String? replyToMessageId}) async {
    throw UnsupportedError('Отправка видео боту пока не реализована.');
  }

  @override
  Future<void> sendDocument(File file, {String? fileSize, String? replyToMessageId}) async {
    throw UnsupportedError('Отправка документов боту пока не реализована.');
  }

  @override
  Future<void> sendAudio(File file, String fileName, {int? audioDuration, String? replyToMessageId}) async {
    throw UnsupportedError('Отправка аудио боту пока не реализована.');
  }

  @override
  Future<void> sendVoice(File file, {int? audioDuration, String? replyToMessageId, List<double>? waveform,}) async {
    throw UnsupportedError('Отправка голосовых сообщений боту пока не реализована.');
  }

  @override
  String get id => bot.id;

  @override
  ChatTargetType get type => ChatTargetType.bot;
}
