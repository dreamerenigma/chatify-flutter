import 'dart:developer';
import 'dart:io';
import 'package:chatify/core/enums/message_type.dart';
import 'package:chatify/core/services/media/media_service.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/chat/models/mention_data_model.dart';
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

    final uid = currentUser.uid;
    final channelRef = channels.doc(channelId);
    final followerRef = channelRef.collection('followers').doc(uid);

    await firestore.runTransaction((transaction) async {
      transaction.set(channelRef, {
        'channelId': channelRef.id,
        'ownerUid': uid,
        'title': title.trim(),
        'description': description.trim(),
        'picture': picture,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'subscribersCount': 1,
      });

      transaction.set(followerRef, { 'uid': uid, 'subscribedAt': FieldValue.serverTimestamp() });
    });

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
        'lastMessage': data['lastMessage'],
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
      'lastMessage': data['lastMessage'],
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
    return channels.doc(channelId).collection('messages');
  }

  /// -- Поток публикаций канала.
  static Stream<List<MessageModel>> getChannelMessages(String channelId) {
    return channelMessages(channelId).orderBy('sent', descending: false).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return MessageModel.fromJson(doc.data(), id: doc.id);
      }).toList();
    });
  }

  /// -- Создание публикации в Firestore.
  static Future<void> createMessage({
    required String channelId,
    required String msg,
    required MessageType type,
    String? fileName,
    String? fileSize,
    int? videoDuration,
    String? caption,
    String? replyToMessageId,
    List<String>? mediaPaths,
    List<MentionDataModel>? mentions,
  }) async {
    final currentUser = auth.currentUser;

    if (currentUser == null) {
      throw Exception('Пользователь не авторизован.');
    }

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
      msg: msg,
      read: '',
      type: type,
      fromId: currentUser.uid,
      sent: Timestamp.now(),
      documentName: fileName,
      fileSize: fileSize,
      videoDuration: videoDuration,
      caption: caption,
      replyToMessageId: replyToMessageId,
      deletedBy: [],
      mentions: mentions ?? [],
      reactions: {},
      deletedAt: null,
      mediaPaths: mediaPaths ?? [],
    );

    final messageData = { ...message.toJson(), 'sent': FieldValue.serverTimestamp() };
    final lastMessageData = { ...message.toJson(), 'id': messageRef.id, 'sent': FieldValue.serverTimestamp() };
    final batch = firestore.batch();

    batch.set(messageRef, messageData);
    batch.update(channels.doc(channelId), { 'lastMessage': lastMessageData, 'updatedAt': FieldValue.serverTimestamp() });

    await batch.commit();
  }

  /// -- Отправка текстовой публикации в канал.
  static Future<void> sendChannelMessage({required String channelId, required String text, String? replyToMessageId, List<MentionDataModel>? mentions}) async {
    final messageText = text.trim();

    if (messageText.isEmpty) return;

    await createMessage(channelId: channelId, msg: messageText, type: MessageType.text, replyToMessageId: replyToMessageId, mentions: mentions);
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

  /// -- Отправка одного изображения в канал.
  static Future<void> sendImageFile(String channelId, File file, {String? replyToMessageId}) async {
    try {
      _validateFile(file);

      final extension = _getExtension(file);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$extension';
      final path = 'channels/$channelId/messages/images/$fileName';

      log('CHANNEL IMAGE: started');
      log('CHANNEL IMAGE: path = $path');

      final uploadedPath = await mediaService.uploadFile(file: file, path: path);

      if (uploadedPath == null || uploadedPath.isEmpty) {
        throw Exception('Не удалось загрузить изображение.');
      }

      await createMessage(channelId: channelId, msg: uploadedPath, type: extension == 'gif' ? MessageType.gif : MessageType.image, replyToMessageId: replyToMessageId);

      log('CHANNEL IMAGE: sent successfully');
    } catch (e, stackTrace) {
      log('CHANNEL IMAGE ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  /// -- Отправка альбома изображений в канал.
  static Future<void> sendChannelImages({required String channelId, required List<File> files, String? caption, String? replyToMessageId}) async {
    if (files.isEmpty) return;

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      final uploadTasks = files.asMap().entries.map((entry) async {
        final index = entry.key;
        final file = entry.value;

        _validateFile(file);

        final extension = _getExtension(file);
        final fileName = '${timestamp}_$index.$extension';
        final path = 'channels/$channelId/messages/images/$fileName';

        return await mediaService.uploadFile(file: file, path: path);
      });

      final uploadedPaths = await Future.wait(uploadTasks);

      if (uploadedPaths.any((path) => path == null || path.isEmpty)) {
        throw Exception('Не удалось загрузить все изображения.');
      }

      final paths = uploadedPaths.cast<String>();

      await createMessage(channelId: channelId, msg: paths.first, type: MessageType.image, caption: caption, replyToMessageId: replyToMessageId, mediaPaths: paths);

      log('CHANNEL: image album sent successfully');
    } catch (e, stackTrace) {
      log('CHANNEL: image album error: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  /// -- Отправка видео в канал.
  static Future<void> sendChannelVideo({required String channelId, required File file, String? fileName, String? fileSize, int? videoDuration, String? replyToMessageId}) async {
    try {
      _validateFile(file);

      final extension = _getExtension(file);
      final generatedFileName = '${DateTime.now().millisecondsSinceEpoch}.$extension';
      final path = 'channels/$channelId/messages/videos/$generatedFileName';
      final localFileSize = await file.length();

      log('CHANNEL VIDEO: started');
      log('CHANNEL VIDEO: path = $path');
      log('CHANNEL VIDEO: size = $localFileSize');

      final uploadUrl = await mediaService.createUploadUrl(path: path);

      if (uploadUrl == null || uploadUrl.isEmpty) {
        throw Exception('Не удалось получить URL загрузки видео.');
      }

      final uploaded = await mediaService.uploadLargeFile(file: file, uploadUrl: uploadUrl, contentType: 'video/mp4');

      if (!uploaded) {
        throw Exception('Не удалось загрузить видео.');
      }

      await createMessage(
        channelId: channelId,
        msg: path,
        type: MessageType.video,
        fileName: fileName ?? generatedFileName,
        fileSize: fileSize ?? localFileSize.toString(),
        videoDuration: videoDuration,
        replyToMessageId: replyToMessageId,
      );

      log('CHANNEL VIDEO: sent successfully');
    } catch (e, stackTrace) {
      log('CHANNEL VIDEO ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  /// -- .
  static Future<bool> subscribeToChannel(String channelId) async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw Exception('Пользователь не авторизован');
    }

    final uid = currentUser.uid;

    final channelRef = channels.doc(channelId);
    final followerRef = channelRef.collection('followers').doc(uid);

    return FirebaseFirestore.instance.runTransaction<bool>((transaction) async {
      final channelSnapshot = await transaction.get(channelRef);

      if (!channelSnapshot.exists) {
        throw Exception('Канал не найден');
      }

      final followerSnapshot = await transaction.get(followerRef);

      if (followerSnapshot.exists) {
        return false;
      }

      transaction.set(followerRef, { 'uid': uid, 'subscribedAt': FieldValue.serverTimestamp() });
      transaction.update(channelRef, { 'subscribersCount': FieldValue.increment(1) });

      return true;
    });
  }

  /// -- Проверка файла.
  static void _validateFile(File file) {
    if (!file.existsSync()) {
      throw Exception('Файл не существует: ${file.path}');
    }

    if (file.lengthSync() == 0) {
      throw Exception('Файл пустой: ${file.path}');
    }
  }

  /// -- Получение расширения файла.
  static String _getExtension(File file) {
    final parts = file.path.split('.');

    if (parts.length < 2 || parts.last.isEmpty) {
      throw Exception('Не удалось определить расширение файла.');
    }

    return parts.last.toLowerCase();
  }
}
