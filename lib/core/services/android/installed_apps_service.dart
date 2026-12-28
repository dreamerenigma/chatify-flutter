import 'package:chatify/features/updates/models/installed_app_model.dart';
import 'package:flutter/services.dart';

class InstalledAppsService {
  static const MethodChannel _channel = MethodChannel('chatify/installed_apps');

  /// Получение установленных приложений,
  /// поддерживающих открытие файлов.
  static Future<List<InstalledAppModel>> getAvailableApps() async {
    try {
      final List<dynamic> result = await _channel.invokeMethod('getAvailableApps',);

      return result.map((app) => InstalledAppModel.fromMap(Map<dynamic, dynamic>.from(app))).toList();
    } on PlatformException catch (e) {
      throw Exception('Не удалось получить список приложений: ${e.message}',);
    }
  }

  /// Открытие выбранного приложения.
  static Future<Map<String, dynamic>?> openApp({required String packageName, String mimeType = '*/*'}) async {
    try {
      final result = await _channel.invokeMethod('openApp', {'packageName': packageName, 'mimeType': mimeType});

      if (result == null) return null;

      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      throw Exception('Не удалось открыть приложение: ${e.message}',);
    }
  }
}
