import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../features/chat/models/recent_file_model.dart';

class RecentFilesService {
  Future<List<RecentFileModel>> getRecentFiles() async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final directories = [Directory('${appDirectory.path}/Downloads'), Directory('${appDirectory.path}/Documents')];
    final List<RecentFileModel> files = [];

    for (final directory in directories) {
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      await for (final entity in directory.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;

        try {
          final stat = await entity.stat();

          if (stat.type != FileSystemEntityType.file) continue;

          final name = entity.uri.pathSegments.last;
          final extension = name.contains('.') ? name.split('.').last.toLowerCase() : '';

          files.add(RecentFileModel(file: entity, name: name, extension: extension, size: stat.size, modifiedAt: stat.modified, directory: directory.path));
        } on FileSystemException {
          continue;
        }
      }
    }

    files.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));

    return files;
  }
}
