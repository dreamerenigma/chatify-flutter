import 'dart:developer';
import 'package:chatify/api/chat_api.dart';
import 'package:chatify/api/mini_apps_session_api.dart';
import 'package:chatify/core/enums/message_type.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../features/mini_apps/models/mini_apps_model.dart';

class MiniAppApi {
  /// -- Authentication.
  static FirebaseAuth auth = FirebaseAuth.instance;

  /// -- Accessing cloud Firestore Database.
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// -- Return current user.
  static User get user => auth.currentUser!;

  /// -- Accessing Firebase Messaging (Push Notification).
  static FirebaseMessaging fMessaging = FirebaseMessaging.instance;

  ///******************* Mini Apps Related APIs *******************
  /// -- Mini Apps collection
  static CollectionReference<Map<String, dynamic>> get miniAppsCollection => firestore.collection('MiniApps');

  /// -- Save or update a Mini App using its own ID.
  static Future<void> saveMiniApp(MiniAppsModel app, {String botId = 'masterBot'}) async {
    await miniAppsCollection.doc(app.id).set({...app.toJson(), 'id': app.id, 'botId': botId}, SetOptions(merge: true));
  }

  /// -- Watch Mini App instance.
  static Stream<DocumentSnapshot<Map<String, dynamic>>> watchMiniAppInstance(String instanceId) {
    return firestore.collection('miniAppInstances').doc(instanceId).snapshots();
  }

  /// -- Get a Mini App by its ID.
  static Future<MiniAppsModel?> getMiniAppById(String appId) async {
    final doc = await miniAppsCollection.doc(appId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return MiniAppsModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  /// -- Get all Mini Apps belonging to a bot.
  static Future<List<MiniAppsModel>> getMiniApps({String botId = 'masterBot'}) async {
    final snapshot = await miniAppsCollection.where('botId', isEqualTo: botId).get();

    return snapshot.docs.map((doc) {
      return MiniAppsModel.fromJson({...doc.data(), 'id': doc.id});
    }).toList();
  }

  /// -- Delete a Mini App by its ID.
  static Future<void> deleteMiniApp(String appId) async {
    await miniAppsCollection.doc(appId).delete();
  }

  /// -- .
  static Future<void> sendMiniAppMessage(UserModel chatUser, MiniAppsModel app) async {
    try {
      final session = await MiniAppsSessionApi.createSession(visibility: 'private', invitedUid: chatUser.id);

      try {
        await ChatApi.sendMessage(chatUser, app.name, MessageType.miniApp, miniAppId: app.id, miniAppInstanceId: session.id);
      } catch (_) {
        await MiniAppsSessionApi.cancelSession(session.id);
        rethrow;
      }
    } catch (e, stackTrace) {
      log('SEND MINI APP MESSAGE ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }
}
