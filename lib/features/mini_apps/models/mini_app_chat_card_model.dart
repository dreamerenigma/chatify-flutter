class MiniAppChatCardModel {
  final String appId;
  final String slug;
  final String name;
  final String? description;
  final String? iconUrl;
  final String sharedBy;
  final DateTime sharedAt;
  final Map<String, dynamic> payload;

  const MiniAppChatCardModel({
    required this.appId,
    required this.slug,
    required this.name,
    required this.sharedBy,
    required this.sharedAt,
    this.description,
    this.iconUrl,
    this.payload = const {},
  });

  factory MiniAppChatCardModel.fromJson(Map<String, dynamic> json) {
    return MiniAppChatCardModel(
      appId: json['appId'] as String,
      slug: json['slug'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      iconUrl: json['iconUrl'] as String?,
      sharedBy: json['sharedBy'] as String,
      sharedAt: DateTime.parse(json['sharedAt'] as String).toUtc(),
      payload: json['payload'] is Map ? Map<String, dynamic>.from(json['payload'] as Map) : const {},
    );
  }

  Map<String, dynamic> toJson() => {
    'appId': appId,
    'slug': slug,
    'name': name,
    'description': description,
    'iconUrl': iconUrl,
    'sharedBy': sharedBy,
    'sharedAt': sharedAt.toUtc().toIso8601String(),
    'payload': payload,
  };
}
