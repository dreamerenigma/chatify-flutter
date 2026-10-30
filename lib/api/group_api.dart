import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:http/http.dart';
import 'package:logger/logger.dart';
import '../core/enums/message_type.dart';
import '../core/services/media/media_service.dart';
import '../features/chat/models/mention_data_model.dart';
import '../features/chat/models/message_model.dart';
import '../features/chat/models/user_model.dart';
import '../features/group/models/group_model.dart';
import 'access_firebase_token.dart';
import 'apis.dart';
import 'chat_api.dart';

///******************* Group Screen Related APIs *******************
class GroupApi {
  /// -- Authentication.
  static FirebaseAuth auth = FirebaseAuth.instance;

  /// -- Accessing cloud Firestore Database.
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// -- Accessing Firebase Storage.
  static FirebaseStorage storage = FirebaseStorage.instance;

  /// -- Accessing media service.
  static MediaService get mediaService => Get.find<MediaService>();

  /// -- Storing self information user.
  static late UserModel me;

  /// -- Return current user.
  static User get user => auth.currentUser!;

  /// -- Getting all messages of a specific group.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getGroupAllMessages(GroupModel group) {
    if (group.id.isEmpty) {
      log('Error: group.id is empty!');
      return Stream.empty();
    }

    final path = 'Groups/${group.id}/messages';

    log('Firestore path: $path');

    return firestore.collection(path).orderBy('sent', descending: true).snapshots();
  }

  /// -- Creating new group.
  static Future<bool> createGroup(GroupModel group, File? imageFile) async {
    try {
      final user = auth.currentUser!;
      final groupId = firestore.collection('Groups').doc().id;

      group.id = groupId;
      group.createdAt = DateTime.now();
      group.creatorName = user.displayName ?? 'Неизвестный пользователь';
      group.members = [user.uid];

      await firestore.collection('Groups').doc(groupId).set(group.toMap());
      await firestore.collection('Users').doc(user.uid).collection('my_group').doc(groupId).set({'groupId': groupId});

      if (imageFile != null) {
        final imageUrl = await uploadGroupImage(groupId, imageFile);

        if (imageUrl == null) {
          return false;
        }

        group.groupImage = imageUrl;
        await firestore.collection('Groups').doc(groupId).update({'groupImage': imageUrl});
      }

      return true;
    } catch (e, stackTrace) {
      log('Error creating group: $e', stackTrace: stackTrace);
      return false;
    }
  }

  /// -- Method to fetch group from Firestore.
  static Future<List<GroupModel>> getGroups() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) {
        return [];
      }

      final querySnapshot = await firestore.collection('Groups').where('members', arrayContains: uid).get();

      return querySnapshot.docs.map((doc) => GroupModel.fromJson(doc.data())).toList();
    } catch (e) {
      log('Error fetching group: $e');
      return [];
    }
  }

  /// -- Method to fetch a single group from Firestore by ID.
  static Future<GroupModel> getGroupById(String groupId) async {
    try {
      final docSnapshot = await firestore.collection('Groups').doc(groupId).get();

      if (docSnapshot.exists && docSnapshot.data() != null) {
        return GroupModel.fromJson(docSnapshot.data()!);
      } else {
        throw Exception('Group with ID $groupId not found');
      }
    } catch (e) {
      log('Error fetching group by ID: $e');
      rethrow;
    }
  }

  /// -- Send group message.
  static Future<void> sendGroupMessage(
    GroupModel group,
    String msg,
    MessageType type, {
    String? fileName,
    String? fileSize,
    String? imageUrl,
    List<MentionDataModel>? mentions,
  }) async {
    if (group.id.isEmpty) {
      log('Error: groupId is empty!');
      return;
    }

    log('Sending message to group with groupId: ${group.id}');

    final now = Timestamp.now();
    final messageId = DateTime.now().millisecondsSinceEpoch.toString();

    final message = MessageModel(
      id: messageId,
      toId: group.id,
      msg: msg,
      read: '',
      type: type,
      fromId: user.uid,
      sent: now,
      documentName: fileName,
      fileSize: fileSize,
      deletedBy: [],
      mentions: [],
      reactions: {},
      deletedAt: null,
      mediaPaths: [],
    );

    final ref = firestore.collection('Groups/${group.id}/messages/');
    log('Firestore path for messages: ${ref.path}');

    try {
      await ref.doc(messageId).set(message.toJson()).then((value) => sendGroupPushNotification(group, type == MessageType.text ? msg : 'image', imageUrl: imageUrl));
      await firestore.collection('Groups').doc(group.id).update({'lastMessageTimestamp': int.parse(messageId)});
    } catch (e) {
      log('Error sending group message: $e');
    }
  }

  /// -- Getting group message of a specific conversation from Firestore Database.
  static Stream<QuerySnapshot<Map<String, dynamic>>> getGroupMessages(GroupModel group,) {
    if (group.id.isEmpty) {
      return Stream.empty();
    }

    final path = 'Groups/${group.id}/messages';

    return firestore.collection(path).orderBy('sent', descending: true).snapshots();
  }

  /// -- Send group image.
  static Future<void> sendGroupImage(GroupModel group, File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    final isGif = ext == 'gif';
    final ref = storage.ref().child('group_images/${group.id}/${DateTime.now().millisecondsSinceEpoch}.$ext');
    final contentType = isGif ? 'image/gif' : 'image/$ext';
    final uploadTask = ref.putFile(file, SettableMetadata(contentType: contentType));

    await uploadTask.then((taskSnapshot) async {
      final imageUrl = await ref.getDownloadURL();

      if (isGif) {
        await sendGroupMessage(group, imageUrl, MessageType.gif);
      } else {
        await sendGroupMessage(group, imageUrl, MessageType.image);
      }
    });
  }

  /// -- Send group video.
  static Future<void> sendGroupVideo(GroupModel group, List<String> members, File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    log('Extension: $ext');

    if (group.id.isEmpty) {
      log('Error: group.id is empty!');
      return;
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final ref = FirebaseStorage.instance.ref().child('videos/${group.id}/$fileName');
    final contentType = 'video/$ext';

    await ref.putFile(file, SettableMetadata(contentType: contentType)).then((p0) async {
      log('Data Transferred: ''${p0.bytesTransferred / 100000} kb');

      final videoUrl = await ref.getDownloadURL();

      await sendGroupMessage(group, videoUrl, MessageType.video);
    });
  }

  /// -- Send group audio.
  static Future<void> sendGroupAudio(GroupModel group, File file, String fileName, {int? audioDuration}) async {
    final ext = file.path.split('.').last.toLowerCase();
    log('Extension: $ext');

    final ref = storage.ref().child('audio/${ChatApi.getConversationId(group.id)}/$fileName');
    final contentType = 'audio/$ext';

    await ref.putFile(file, SettableMetadata(contentType: contentType)).then((p0) async {
      log('Data Transferred: ${p0.bytesTransferred / 100000} kb');

      final audioUrl = await ref.getDownloadURL();

      await sendGroupMessage(group, audioUrl, MessageType.audio);
    });
  }

  /// -- Send group voice message.
  static Future<String> sendVoiceMessage(
    GroupModel group,
    String localPath, {
    String? fileName,
    String? fileSize,
    int? audioDuration,
    String? replyToMessageId,
    List<double>? waveform,
  }) async {
    final file = File(localPath);

    if (!await file.exists()) {
      throw Exception('Voice file does not exist: $localPath');
    }

    final actualFileSize = await file.length();
    if (actualFileSize == 0) {
      throw Exception('Voice file is empty: $localPath');
    }

    final conversationId = ChatApi.getConversationId(group.id);
    final messageId = DateTime.now().millisecondsSinceEpoch.toString();
    final actualFileName = fileName ?? 'voice.m4a';
    final ext = actualFileName.contains('.') ? actualFileName.split('.').last.toLowerCase() : 'm4a';
    final ref = storage.ref().child('voices/$conversationId/$messageId.$ext');

    await ref.putFile(file, SettableMetadata(contentType: 'audio/$ext'));

    final voiceUrl = await ref.getDownloadURL();

    await sendGroupMessage(group, voiceUrl, MessageType.voice);

    return messageId;
  }

  /// -- Send group document.
  static Future<void> sendGroupDocument(GroupModel group, List<String> members, File file) async {
    final ext = file.path.split('.').last.toLowerCase();
    log('Extension: $ext');

    if (group.id.isEmpty) {
      log('Error: group.id is empty!');
      return;
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final ref = FirebaseStorage.instance.ref().child('documents/${group.id}/$fileName');
    final contentType = APIs.getContentType(ext);

    log('Content Type: $contentType');

    try {
      final uploadTask = ref.putFile(file, SettableMetadata(contentType: contentType));

      await uploadTask.whenComplete(() async {
        final documentUrl = await ref.getDownloadURL();

        log('Document URL: $documentUrl');

        await sendGroupMessage(group, documentUrl, MessageType.document, fileName: file.path.split('/').last);
      });
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        log('File not found at the specified reference.');
      } else {
        log('Firebase error: ${e.code} - ${e.message}');
      }
    } catch (e) {
      log('An unexpected error occurred: $e');
    }
  }

  /// -- Sending push notification.
  static Future<void> sendGroupPushNotification(GroupModel groupId, String msg, {String? imageUrl}) async {
    final logger = Logger();
    try {
      AccessFirebaseToken accessToken = AccessFirebaseToken();
      String bearerToken = await accessToken.getAccessToken();

      final body = {
        "message": {
          "token": groupId.pushToken,
          "notification": {
            "title": me.name,
            "body": msg,
            "image": imageUrl,
          },
          "data": {
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            "image": imageUrl,
          },
        },
      };

      var res = await post(
        Uri.parse('https://fcm.googleapis.com/v1/projects/chatify-6fdfb/messages:send'),
        headers: {
          "Content-Type": "application/json",
          'Authorization': 'Bearer $bearerToken',
        },
        body: jsonEncode(body),
      );

      logger.d("Response statusCode: ${res.statusCode}");
      logger.d("Response body: ${res.body}");

      if (res.statusCode != 200) {
        throw Exception('Failed to send push notification');
      }
    } catch (e) {
      logger.d("\nsendPushNotification: $e");
    }
  }

  /// -- Method to upload an image to Firebase Storage.
  static Future<String?> uploadGroupImageToFirebaseStorage(String groupId, File file) async {
    try {
      final ext = file.path.split('.').last;
      log('Uploading file: ${file.path}, extension: $ext');

      final ref = FirebaseStorage.instance.ref().child('group_pictures/$groupId.$ext');
      await ref.putFile(file, SettableMetadata(contentType: 'image/$ext'));

      final downloadURL = await ref.getDownloadURL();
      log('Image uploaded successfully. URL: $downloadURL');
      return downloadURL;
    } catch (e, stackTrace) {
      log('Error uploading image to Firebase Storage: $e');
      log('StackTrace: $stackTrace');
      return null;
    }
  }

  /// -- Upload group image to Yandex Disk.
  static Future<String?> uploadGroupImage(String groupId, File file) async {
    try {
      final ext = file.path.split('.').last.toLowerCase();
      final path = 'groups/$groupId.$ext';
      final imagePath = await mediaService.uploadFile(file: file, path: path);

      if (imagePath == null) {
        log('Failed to upload group image: $path');
        return null;
      }

      log('Group image uploaded: $imagePath');

      return imagePath;
    } catch (e, stackTrace) {
      log('Error uploading group image: $e', stackTrace: stackTrace);
      return null;
    }
  }

  /// -- Update group picture.
  static Future<String?> updateGroupPicture(String groupId, File file) async {
    try {
      final ext = file.path.split('.').last.toLowerCase();
      final path = 'groups/$groupId.$ext';

      log('Uploading group picture: $path');

      final imagePath = await mediaService.uploadFile(file: file, path: path);

      if (imagePath == null) {
        log('Failed to upload group picture: $path');
        return null;
      }

      await firestore.collection('Groups').doc(groupId).update({'image': imagePath});

      log('Group picture updated: $imagePath');

      return imagePath;
    } catch (e, stackTrace) {
      log('Error updating group picture: $e', stackTrace: stackTrace);

      return null;
    }
  }

  /// -- Delete group picture.
  static Future<void> deleteGroupPicture(String groupId, String imagePath) async {
    try {
      if (imagePath.isEmpty || imagePath == 'null') {
        await firestore.collection('Groups').doc(groupId).update({'image': null});

        return;
      }

      await mediaService.delete(imagePath);
      await firestore.collection('Groups').doc(groupId).update({'image': null});

      log('Group picture deleted: $imagePath');
    } catch (e, stackTrace) {
      log('Error deleting group picture: $e', stackTrace: stackTrace);
    }
  }
}
