import 'dart:io';
import 'package:chatify/core/enums/chat_target_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../api/group_api.dart';
import '../../../core/enums/message_type.dart';
import '../../../utils/helper/date_util.dart';
import '../../../domain/targets/chat_target.dart';
import '../../chat/models/mention_data_model.dart';

class GroupModel implements ChatTarget {
  @override
  late String id;
  late String ownerId;
  late String groupName;
  late String groupImage;
  late String groupDescription;
  late DateTime createdAt;
  late String creatorName;
  late List<String> members;
  late String pushToken;
  late int lastMessageTimestamp;

  GroupModel({
    required this.id,
    required this.ownerId,
    required this.groupName,
    required this.groupImage,
    required this.groupDescription,
    required this.createdAt,
    required this.creatorName,
    required this.members,
    required this.pushToken,
    required this.lastMessageTimestamp,
  });

  bool get isCreated => groupName.isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'groupId': id,
      'ownerId': ownerId,
      'groupName': groupName,
      'groupImage': groupImage,
      'groupDescription': groupDescription,
      'createdAt': Timestamp.fromDate(createdAt),
      'creatorName': creatorName,
      'members': members,
      'push_token': pushToken,
      'lastMessageTimestamp': lastMessageTimestamp,
    };
  }

  factory GroupModel.fromDoc(DocumentSnapshot doc) {
    final json = doc.data() as Map<String, dynamic>;
    return GroupModel(
      id: doc.id,
      ownerId: json['ownerId'] ?? '',
      groupName: json['groupName'] ?? '',
      groupImage: json['groupImage'] ?? '',
      groupDescription: json['groupDescription'] ?? '',
      createdAt: DateUtil.parseDateTime(json['createdAt']),
      creatorName: json['creatorName'] ?? '',
      members: List<String>.from(json['members'] ?? []),
      pushToken: json['push_token'] ?? '',
      lastMessageTimestamp: json['lastMessageTimestamp'] ?? 0,
    );
  }

  GroupModel.fromJson(Map<String, dynamic> json){
    id = json['id'] ?? json['groupId'] ?? '';
    ownerId = json['ownerId'] ?? '';
    groupName = json['groupName'] ?? '';
    groupImage = json['groupImage'] ?? '';
    groupDescription = json['groupDescription'] ?? '';
    createdAt = DateUtil.parseDateTime(json['createdAt']);
    creatorName = json['creatorName'] ?? '';
    members = List<String>.from(json['members'] ?? []);
    pushToken = json['push_token'] ?? '';
    lastMessageTimestamp = json['lastMessageTimestamp'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'groupName': groupName,
      'groupImage': groupImage,
      'groupDescription': groupDescription,
      'createdAt': Timestamp.fromDate(createdAt),
      'creatorName': creatorName,
      'members': members,
      'push_token': pushToken,
      'lastMessageTimestamp': lastMessageTimestamp,
    };
  }

  @override
  Future<void> sendText(String text, {String? replyToMessageId, List<MentionDataModel>? mentions}) async {
    await GroupApi.sendGroupMessage(this, text, MessageType.text);
  }

  @override
  Future<void> sendImage(File file, {String? replyToMessageId}) async {
    await GroupApi.sendGroupImage(this, file);
  }

  @override
  Future<void> sendImages(List<File> files, {String? caption, String? replyToMessageId}) {
    throw UnsupportedError('Отправка нескольких изображений в группу пока не реализована.');
  }

  @override
  Future<void> sendVideo(File file, {String? fileName, String? fileSize, int? videoDuration, String? replyToMessageId}) async {
    await GroupApi.sendGroupVideo(this, members, file);
  }

  @override
  Future<void> sendDocument(File file, {String? fileSize, String? replyToMessageId}) async {
    await GroupApi.sendGroupDocument(this, members, file);
  }

  @override
  Future<void> sendAudio(File file, String fileName, {int? audioDuration, String? replyToMessageId}) async {
    await GroupApi.sendGroupAudio(this, file, fileName, audioDuration: audioDuration);
  }

  @override
  Future<void> sendVoice(File file, {int? audioDuration, String? replyToMessageId, List<double>? waveform}) async {
    await GroupApi.sendVoiceMessage(this, file.path, fileName: 'voice.m4a', audioDuration: audioDuration, replyToMessageId: replyToMessageId, waveform: waveform);
  }

  @override
  ChatTargetType get type => ChatTargetType.group;
}
