import 'dart:developer';
import 'dart:io' show Platform;
import 'package:chatify/utils/shader_warm_up.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get_storage/get_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'app/app.dart';
import 'app/di/dependency_injection.dart';
import 'core/services/notifications/notification_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  /// -- Initialize application dependencies and services.
  WidgetsFlutterBinding.ensureInitialized();

  /// -- Initialize Notification service.
  if (!kIsWeb && Platform.isWindows) {
    await NotificationService.init();
  }

  /// -- Initialize Media Kit.
  MediaKit.ensureInitialized();

  /// -- GetX Local Storage.
  await GetStorage.init();

  /// -- Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform).then((FirebaseApp value) {});

  /// -- Initialize application services.
  await initApp();

  /// -- Firebase ID Token (DEBUG).
  final firebaseUser = await FirebaseAuth.instance.authStateChanges().first;

  if (firebaseUser != null) {
    final idToken = await firebaseUser.getIdToken();

    if (idToken != null) {
      log('========== FIREBASE ID TOKEN ==========');
      log(idToken);
      log('=======================================');
    } else {
      log('Failed to obtain Firebase ID Token');
    }
  } else {
    log('Firebase user is not authenticated');
  }

  /// -- Shader Warm-Up.
  preloadShader();

  /// -- .
  await initializeDependencies();

  /// -- Run the application.
  runApp(const App());
}
