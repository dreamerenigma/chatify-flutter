class GameSessionInvitationModel {
  final String? invitedUid;
  final DateTime invitedAt;
  final DateTime? respondedAt;

  const GameSessionInvitationModel({
    required this.invitedUid,
    required this.invitedAt,
    required this.respondedAt,
  });

  factory GameSessionInvitationModel.fromJson(Map<String, dynamic> json) {
    return GameSessionInvitationModel(
      invitedUid: json['invitedUid'] as String?,
      invitedAt: DateTime.parse(json['invitedAt'] as String).toUtc(),
      respondedAt: json['respondedAt'] == null ? null : DateTime.parse(json['respondedAt'] as String).toUtc(),
    );
  }
}
