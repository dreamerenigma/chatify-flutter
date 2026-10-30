class MiniAppSessionModel {
  final String id;
  final String appId;
  final String userId;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final Map<String, dynamic> metadata;

  const MiniAppSessionModel({
    required this.id,
    required this.appId,
    required this.userId,
    required this.status,
    required this.startedAt,
    this.endedAt,
    this.metadata = const {},
  });

  factory MiniAppSessionModel.fromJson(Map<String, dynamic> json) {
    return MiniAppSessionModel(
      id: json['id'] as String? ?? '',
      appId: json['appId'] as String,
      userId: json['userId'] as String,
      status: json['status'] as String? ?? 'active',
      startedAt: DateTime.parse(json['startedAt'] as String).toUtc(),
      endedAt: json['endedAt'] == null ? null : DateTime.parse(json['endedAt'] as String).toUtc(),
      metadata: json['metadata'] is Map ? Map<String, dynamic>.from(json['metadata'] as Map) : const {},
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'appId': appId,
    'userId': userId,
    'status': status,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'endedAt': endedAt?.toUtc().toIso8601String(),
    'metadata': metadata,
  };
}
