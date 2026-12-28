class GameSessionParticipantModel {
  final String uid;
  final String role;
  final DateTime? joinedAt;

  const GameSessionParticipantModel({
    required this.uid,
    required this.role,
    required this.joinedAt,
  });

  factory GameSessionParticipantModel.fromJson(Map<String, dynamic> json) {
    return GameSessionParticipantModel(
      uid: json['uid'] as String,
      role: json['role'] as String,
      joinedAt: json['joinedAt'] == null ? null : DateTime.parse(json['joinedAt'] as String).toUtc(),
    );
  }
}
