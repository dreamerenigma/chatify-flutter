import 'dart:typed_data';

class InstalledAppModel {
  final String packageName;
  final String appName;
  final Uint8List icon;
  final List<String> mimeTypes;

  const InstalledAppModel({
    required this.packageName,
    required this.appName,
    required this.icon,
    required this.mimeTypes,
  });

  factory InstalledAppModel.fromMap(Map<dynamic, dynamic> map) {
    return InstalledAppModel(
      packageName: map['packageName'] as String,
      appName: map['appName'] as String,
      icon: map['icon'] as Uint8List,
      mimeTypes: List<String>.from(map['mimeTypes']),
    );
  }
}
