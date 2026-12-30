import 'dart:io';
import 'package:chatify/api/channel_api.dart';
import 'package:chatify/core/enums/chat_target_type.dart';
import 'package:chatify/domain/targets/chat_target.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/chat/models/mention_data_model.dart';

class ChannelChatTarget implements ChatTarget {
  final ChannelModel channel;

  ChannelChatTarget(this.channel);

  @override
  String get id => channel.id;

  @override
  ChatTargetType get type => ChatTargetType.channel;

  @override
  Future<void> sendAudio(File file, String fileName, {int? audioDuration, String? replyToMessageId}) {
    throw UnimplementedError();
  }

  @override
  Future<void> sendDocument(File file, {String? fileSize, String? replyToMessageId}) {
    throw UnimplementedError();
  }

  @override
  Future<void> sendImage(File file, {String? replyToMessageId}) async {
    await ChannelApi.sendImageFile(channel.id, file, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendImages(List<File> files, {String? caption, String? replyToMessageId}) async {
    await ChannelApi.sendChannelImages(channelId: channel.id, files: files, caption: caption, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendText(String text, {String? replyToMessageId, List<MentionDataModel>? mentions}) async {
    await ChannelApi.sendChannelMessage(channelId: channel.id, text: text);
  }

  @override
  Future<void> sendVideo(File file, {String? fileName, String? fileSize, int? videoDuration, String? replyToMessageId}) async {
    await ChannelApi.sendChannelVideo(channelId: channel.id, file: file, fileName: fileName, fileSize: fileSize, videoDuration: videoDuration, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendVoice(File file, {int? audioDuration, String? replyToMessageId, List<double>? waveform}) {
    throw UnimplementedError();
  }
}
