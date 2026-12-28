import 'dart:developer';
import 'dart:io';
import 'package:chatify/core/enums/message_type.dart';
import 'package:chatify/core/services/media/media_service.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:getxify/core/src/get_main.dart';
import 'package:getxify/instance/src/extension_instance.dart';

class ChannelApi {
  /// -- Authentication.
  static FirebaseAuth auth = FirebaseAuth.instance;

  /// -- Accessing cloud Firestore Database.
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// -- Accessing media service.
  static MediaService get mediaService => Get.find<MediaService>();

  /// -- .
  static CollectionReference<Map<String, dynamic>> get channels => firestore.collection('Channels');

  /// -- Создание канала.
  static Future<String> createChannel({required String channelId, required String title, required String description, String? picture}) async {
    final currentUser = auth.currentUser;

    if (currentUser == null) {
      throw Exception('Пользователь не авторизован.');
    }

    final channelRef = channels.doc(channelId);

    final channelData = {
      'channelId': channelRef.id,
      'ownerUid': currentUser.uid,
      'title': title.trim(),
      'description': description.trim(),
      'picture': picture,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'subscribersCount': 0,
    };

    await channelRef.set(channelData);

    return channelRef.id;
  }

  /// -- .
  static Future<List<ChannelModel>> getChannels() async {
    final snapshot = await firestore.collection('Channels').get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return ChannelModel.fromJson({
        'id': doc.id,
        'name': data['title'] ?? '',
        'description': data['description'] ?? '',
        'image': data['picture'] ?? '',
        'ownerId': data['ownerUid'] ?? '',
        'createdAt': data['createdAt'] ?? Timestamp.now(),
        'subscribersCount': data['subscribersCount'] ?? 0,
        'isPublic': true,
        'isVerified': false,
      });
    }).toList();
  }

  /// -- .
  static Future<ChannelModel?> getChannelById(String channelId) async {
    final doc = await channels.doc(channelId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    final data = doc.data()!;

    return ChannelModel.fromJson({
      'id': doc.id,
      'name': data['title'] ?? '',
      'description': data['description'] ?? '',
      'image': data['picture'] ?? '',
      'ownerId': data['ownerUid'] ?? '',
      'createdAt': data['createdAt'] ?? Timestamp.now(),
      'subscribersCount': data['subscribersCount'] ?? 0,
      'isPublic': true,
      'isVerified': false,
    });
  }

  /// -- Upload channel profile image to Yandex Disk.
  static Future<String?> uploadChannelImage(String channelId, File file) async {
    try {
      final ext = file.path.split('.').last.toLowerCase();
      final path = 'channels/$channelId/images/channel.$ext';
      final imagePath = await mediaService.uploadFile(file: file, path: path);

      if (imagePath == null) {
        log('Failed to upload channel image: $path');
        return null;
      }

      log('Channel profile image uploaded: $imagePath');

      return imagePath;
    } catch (e) {
      log('Error uploading channel profile image: $e');
      return null;
    }
  }

  /// -- Получение коллекции публикаций канала.
  static CollectionReference<Map<String, dynamic>> channelMessages(String channelId) {
    return channels.doc(channelId).collection('Messages');
  }

  /// -- Поток публикаций канала.
  static Stream<List<MessageModel>> getChannelMessages(String channelId) {
    return channelMessages(channelId).orderBy('sent', descending: false).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return MessageModel.fromJson(doc.data(), id: doc.id);
      }).toList();
    });
  }

  /// -- Отправка текстовой публикации в канал.
  static Future<void> sendChannelMessage({required String channelId, required String text}) async {
    final currentUser = auth.currentUser;

    if (currentUser == null) {
      throw Exception('Пользователь не авторизован.');
    }

    final messageText = text.trim();

    if (messageText.isEmpty) return;

    final channelSnapshot = await channels.doc(channelId).get();

    if (!channelSnapshot.exists) {
      throw Exception('Канал не найден.');
    }

    final channelData = channelSnapshot.data();

    if (channelData == null || channelData['ownerUid'] != currentUser.uid) {
      throw Exception('У вас нет прав на публикацию в этом канале.');
    }

    final messageRef = channelMessages(channelId).doc();

    final message = MessageModel(
      id: messageRef.id,
      toId: channelId,
      msg: messageText,
      read: '',
      type: MessageType.text,
      fromId: currentUser.uid,
      sent: Timestamp.now(),
      deletedBy: [],
      mentions: [],
      reactions: {},
      deletedAt: null,
    );

    await messageRef.set({...message.toJson(), 'sent': FieldValue.serverTimestamp()});
  }

  /// -- Получение администраторов канала.
  static Stream<List<UserModel>> getChannelAdmins(String channelId) {
    return channels.doc(channelId).collection('Admins').snapshots().asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        return <UserModel>[];
      }

      final userSnapshots = await Future.wait(snapshot.docs.map((adminDoc) => firestore.collection('Users').doc(adminDoc.id).get()));

      return userSnapshots.where((userDoc) => userDoc.exists && userDoc.data() != null).map((userDoc) => UserModel.fromDocument(userDoc)).toList();
    });
  }
}
