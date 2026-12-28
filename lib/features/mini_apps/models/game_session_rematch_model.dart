class GameSessionRematchModel {
  final String status;
  final String requestedByUid;
  final String targetUid;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? respondedAt;
  final String? newSessionId;

  const GameSessionRematchModel({
    required this.status,
    required this.requestedByUid,
    required this.targetUid,
    required this.createdAt,
    required this.expiresAt,
    required this.respondedAt,
    required this.newSessionId,
  });

  factory GameSessionRematchModel.fromJson(Map<String, dynamic> json) {
    return GameSessionRematchModel(
      status: json['status'] as String,
      requestedByUid: json['requestedByUid'] as String,
      targetUid: json['targetUid'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      expiresAt: DateTime.parse(json['expiresAt'] as String).toUtc(),
      respondedAt: json['respondedAt'] == null ? null : DateTime.parse(json['respondedAt'] as String).toUtc(),
      newSessionId: json['newSessionId'] as String?,
    );
  }
}
