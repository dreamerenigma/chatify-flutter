import 'dart:convert';
import 'dart:developer';
import 'package:chatify/api/apis.dart';
import 'package:chatify/utils/constants/app_keys.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../../firebase_options.dart';

class ChatifyAccount {
  final String uid;
  final String appName;
  final String displayName;
  final String email;
  final String photoUrl;

  const ChatifyAccount({
    required this.uid,
    required this.appName,
    required this.displayName,
    required this.email,
    required this.photoUrl,
  });

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'appName': appName,
    'displayName': displayName,
    'email': email,
    'photoUrl': photoUrl,
  };

  factory ChatifyAccount.fromJson(Map<String, dynamic> json) {
    return ChatifyAccount(
      uid: json['uid'] as String,
      appName: json['appName'] as String,
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String? ?? '',
    );
  }
}

class AccountManager {
  static final AccountManager instance = AccountManager();

  final Uuid _uuid = const Uuid();

  Future<List<ChatifyAccount>> getAccounts() async {
    final preferences = await SharedPreferences.getInstance();
    final data = preferences.getString(AppKeys.accountsKey);

    if (data == null || data.isEmpty) return [];

    try {
      final decoded = jsonDecode(data) as List<dynamic>;

      return decoded.map((item) => ChatifyAccount.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<FirebaseApp> createSecondaryApp() async {
    final appName = 'chatify_account_${_uuid.v4()}';

    return Firebase.initializeApp(name: appName, options: DefaultFirebaseOptions.currentPlatform);
  }

  FirebaseAuth getAuth(FirebaseApp app) {
    return FirebaseAuth.instanceFor(app: app);
  }

  FirebaseFirestore getFirestore(FirebaseApp app) {
    return FirebaseFirestore.instanceFor(app: app);
  }

  Future<void> saveAccount({required FirebaseApp app, required User user}) async {
    final accounts = await getAccounts();

    log('========== SAVE CHATIFY ACCOUNT ==========');
    log('UID: ${user.uid}');
    log('EMAIL: ${user.email}');
    log('APP NAME: ${app.name}');
    log('EXISTING ACCOUNTS: ${accounts.length}');

    final existingIndex = accounts.indexWhere((account) => account.uid == user.uid);
    final account = ChatifyAccount(uid: user.uid, appName: app.name, displayName: user.displayName ?? '', email: user.email ?? '', photoUrl: user.photoURL ?? '');

    if (existingIndex >= 0) {
      accounts[existingIndex] = account;
    } else {
      accounts.add(account);
    }

    final preferences = await SharedPreferences.getInstance();

    final saved = await preferences.setString(AppKeys.accountsKey, jsonEncode(accounts.map((account) => account.toJson()).toList()));

    log('SAVE RESULT: $saved');
    log('TOTAL ACCOUNTS AFTER SAVE: ${accounts.length}');
    log('==========================================');
  }

  Future<FirebaseApp?> restoreApp(ChatifyAccount account) async {
    try {
      return Firebase.app(account.appName);
    } on FirebaseException {
      return Firebase.initializeApp(name: account.appName, options: DefaultFirebaseOptions.currentPlatform);
    }
  }

  Future<void> switchAccount(ChatifyAccount account) async {
    log('========== SWITCH CHATIFY ACCOUNT ==========');
    log('TARGET UID: ${account.uid}');
    log('TARGET APP: ${account.appName}');

    final app = await restoreApp(account);

    if (app == null) {
      throw Exception('Не удалось восстановить Firebase App.');
    }

    final targetAuth = getAuth(app);
    final targetFirestore = getFirestore(app);
    final currentUser = targetAuth.currentUser;

    if (currentUser == null || currentUser.uid != account.uid) {
      throw Exception('Firebase-сессия аккаунта ${account.email} не восстановлена.');
    }

    await APIs.switchFirebaseAccount(targetAuth: targetAuth, targetFirestore: targetFirestore);

    log('ACCOUNT SWITCH SUCCESS');
    log('============================================');
  }
}
