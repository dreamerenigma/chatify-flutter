import 'dart:io';

class RecentFileModel {
  final File file;
  final String name;
  final String extension;
  final int size;
  final DateTime modifiedAt;
  final String directory;

  const RecentFileModel({
    required this.file,
    required this.name,
    required this.extension,
    required this.size,
    required this.modifiedAt,
    required this.directory,
  });
}
