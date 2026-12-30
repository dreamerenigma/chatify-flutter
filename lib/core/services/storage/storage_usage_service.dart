import 'dart:io';
import 'package:path_provider/path_provider.dart';

class StorageUsageService {
  /// Возвращает суммарный размер локальных файлов Chatify в байтах.
  static Future<int> calculateUsedBytes() async {
    final directories = <Directory>[];

    try {
      directories.add(await getApplicationSupportDirectory());
    } catch (_) {}

    try {
      directories.add(await getApplicationDocumentsDirectory());
    } catch (_) {}

    try {
      directories.add(await getTemporaryDirectory());
    } catch (_) {}

    try {
      final externalDirectory = await getExternalStorageDirectory();

      if (externalDirectory != null) {
        directories.add(externalDirectory);
      }
    } catch (_) {}

    final uniquePaths = directories.map((dir) => dir.path).toSet();

    var totalBytes = 0;

    for (final path in uniquePaths) {
      final directory = Directory(path);

      if (!await directory.exists()) continue;

      try {
        await for (final entity in directory.list(recursive: true, followLinks: false)) {
          if (entity is! File) continue;

          try {
            totalBytes += await entity.length();
          } catch (_) {}
        }
      } catch (_) {}
    }

    return totalBytes;
  }
}
