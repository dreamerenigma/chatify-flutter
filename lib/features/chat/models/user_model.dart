import 'dart:developer';
import 'dart:io';
import 'package:chatify/core/enums/chat_target_type.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../api/chat_api.dart';
import '../../../common/entities/base_chat_entity.dart';
import '../../../core/enums/message_type.dart';
import '../../../utils/helper/date_util.dart';
import '../../../domain/targets/chat_target.dart';
import '../../personalization/models/social_link_model.dart';
import 'mention_data_model.dart';

class UserModel implements ChatTarget, BaseChatEntity {
  @override
  late String id;
  late String image;
  late String about;
  late String status;
  @override
  late String phoneNumber;
  @override
  late String name;
  @override
  late String surname;
  late String username;
  late List<SocialLinkModel> links;
  @override
  late DateTime createdAt;
  late bool isOnline;
  late bool isFavorite;
  late DateTime lastActive;
  late String pushToken;
  late String email;
  late bool isTyping;
  late String role;

  UserModel({
    required this.id,
    required this.image,
    required this.about,
    required this.status,
    required this.phoneNumber,
    required this.name,
    required this.surname,
    required this.username,
    required this.links,
    required this.createdAt,
    required this.isOnline,
    required this.isFavorite,
    required this.lastActive,
    required this.pushToken,
    required this.email,
    required this.isTyping,
    required this.role,
  });

  UserModel copyWith({
    String? id,
    String? image,
    String? about,
    String? status,
    String? phoneNumber,
    String? name,
    String? surname,
    String? username,
    List<SocialLinkModel>? links,
    DateTime? createdAt,
    bool? isOnline,
    bool? isFavorite,
    DateTime? lastActive,
    String? pushToken,
    String? email,
    bool? isTyping,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      image: image ?? this.image,
      about: about ?? this.about,
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      surname: surname ?? this.surname,
      username: username ?? this.username,
      links: links ?? this.links,
      createdAt: createdAt ?? this.createdAt,
      isOnline: isOnline ?? this.isOnline,
      isFavorite: isFavorite ?? this.isFavorite,
      lastActive: lastActive ?? this.lastActive,
      pushToken: pushToken ?? this.pushToken,
      email: email ?? this.email,
      isTyping: isTyping ?? this.isTyping,
      role: role ?? this.role,
    );
  }

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      image: data['image'] ?? '',
      about: data['about'] ?? '',
      phoneNumber: data['phone_number'] ?? '',
      status: data['status'] ?? '',
      name: data['name'] ?? '',
      surname: data['surname'] ?? '',
      username: data['username'] ?? '',
      links: (data['links'] as List?)?.whereType<Map>().map((item) => SocialLinkModel.fromJson(Map<String, dynamic>.from(item))).toList() ?? [],
      createdAt: (data['created_at'] as Timestamp).toDate(),
      isOnline: data['is_online'] ?? false,
      isFavorite: data['is_favorite'] ?? false,
      lastActive: (data['last_active'] as Timestamp).toDate(),
      pushToken: data['push_token'] ?? '',
      email: data['email'] ?? '',
      isTyping: data['is_typing'] ?? false,
      role: data['role'] ?? 'User',
    );
  }

  UserModel.fromJson(Map<String, dynamic> json) {
    image = json['image'] ?? '';
    about = json['about'] ?? '';
    phoneNumber = json['phone_number'] ?? '';
    status = json['status'] ?? '';
    name = json['name'] ?? '';
    surname = json['surname'] ?? '';
    username = json['username'] ?? '';
    links = (json['links'] as List?)?.whereType<Map>().map((item) => SocialLinkModel.fromJson(Map<String, dynamic>.from(item))).toList() ?? [];
    createdAt = DateUtil.parseDateTime(json['created_at']);
    lastActive = DateUtil.parseDateTime(json['last_active']);
    isOnline = json['is_online'] ?? false;
    isFavorite = json['is_favorite'] ?? false;
    id = json['id'] ?? '';
    pushToken = json['push_token'] ?? '';
    email = json['email'] ?? '';
    isTyping = json['is_typing'] ?? false;
    role = json['role'] ?? 'User';
  }

  Map<String, dynamic> toJson() {
    return {
      'image': image,
      'about': about,
      'status': status,
      'phone_number': phoneNumber,
      'name': name,
      'surname': surname,
      'username': username,
      'links': links,
      'created_at': createdAt.toIso8601String(),
      'is_online': isOnline,
      'is_favorite': isFavorite,
      'last_active': lastActive.toIso8601String(),
      'id': id,
      'push_token': pushToken,
      'email': email,
      'is_typing': isTyping,
      'role': role,
    };
  }

  @override
  Future<void> sendText(String text, {String? replyToMessageId, List<MentionDataModel>? mentions}) async {
    log('USER MODEL RECEIVED MENTIONS: ${mentions?.length}');
    log('USER MODEL MENTIONS: ${mentions?.map((m) => m.toJson()).toList()}');

    await ChatApi.sendMessage(this, text, MessageType.text, replyToMessageId: replyToMessageId, mentions: mentions ?? []);
  }

  @override
  Future<void> sendImage(File file, {String? replyToMessageId}) async {
    await ChatApi.sendChatImage(this, file, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendImages(List<File> files, {String? caption, String? replyToMessageId}) async {
    if (files.isEmpty) return;

    await ChatApi.sendChatImages(this, files, caption: caption, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendVideo(File file, {String? fileName, String? fileSize, int? videoDuration, String? replyToMessageId}) async {
    await ChatApi.sendVideoMessage(this, file.path, fileName: fileName, fileSize: fileSize, videoDuration: videoDuration, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendDocument(File file, {String? fileSize, String? replyToMessageId}) async {
    await ChatApi.sendChatDocument(this, file, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendAudio(File file, String fileName, {int? audioDuration, String? replyToMessageId}) async {
    await ChatApi.sendChatAudio(this, file, fileName, audioDuration: audioDuration, replyToMessageId: replyToMessageId);
  }

  @override
  Future<void> sendVoice(File file, {int? audioDuration, String? replyToMessageId, List<double>? waveform}) async {
    await ChatApi.sendVoiceMessage(this, file.path, fileName: 'voice.m4a', audioDuration: audioDuration, replyToMessageId: replyToMessageId, waveform: waveform);
  }

  @override
  ChatTargetType get type => ChatTargetType.user;
}
