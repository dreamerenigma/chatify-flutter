class MiniAppManifestModel {
  final String appId;
  final String version;
  final String entrypoint;
  final List<String> permissions;
  final List<String> capabilities;
  final List<String> allowedOrigins;
  final Map<String, dynamic> config;

  const MiniAppManifestModel({
    required this.appId,
    required this.version,
    required this.entrypoint,
    this.permissions = const [],
    this.capabilities = const [],
    this.allowedOrigins = const [],
    this.config = const {},
  });

  factory MiniAppManifestModel.fromJson(Map<String, dynamic> json) {
    return MiniAppManifestModel(
      appId: json['appId'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      entrypoint: json['entrypoint'] as String? ?? '/',
      permissions: _stringList(json['permissions']),
      capabilities: _stringList(json['capabilities']),
      allowedOrigins: _stringList(json['allowedOrigins']),
      config: json['config'] is Map ? Map<String, dynamic>.from(json['config'] as Map) : const {},
    );
  }

  Map<String, dynamic> toJson() => {
    'appId': appId,
    'version': version,
    'entrypoint': entrypoint,
    'permissions': permissions,
    'capabilities': capabilities,
    'allowedOrigins': allowedOrigins,
    'config': config,
  };

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];

    return value.whereType<String>().toList();
  }
}
