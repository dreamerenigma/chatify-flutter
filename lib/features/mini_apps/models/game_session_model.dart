import 'package:chatify/features/mini_apps/models/game_session_invitation_model.dart';
import 'package:chatify/features/mini_apps/models/game_session_participant_model.dart';
import 'package:chatify/features/mini_apps/models/game_session_rematch_model.dart';
import 'package:chatify/features/mini_apps/models/game_state_model.dart';

class GameSessionModel {
  final String id;
  final String gameType;
  final String status;
  final String visibility;
  final String hostUid;
  final String? guestUid;
  final List<GameSessionParticipantModel> participants;
  final GameSessionInvitationModel? invitation;
  final GameStateModel? gameState;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime? expiresAt;
  final GameSessionRematchModel? rematch;

  const GameSessionModel({
    required this.id,
    required this.gameType,
    required this.status,
    required this.visibility,
    required this.hostUid,
    required this.guestUid,
    required this.participants,
    required this.invitation,
    required this.gameState,
    required this.createdAt,
    required this.updatedAt,
    required this.startedAt,
    required this.finishedAt,
    required this.expiresAt,
    required this.rematch,
  });

  factory GameSessionModel.fromJson(Map<String, dynamic> json) {
    return GameSessionModel(
      id: json['id'] as String,
      gameType: json['gameType'] as String,
      status: json['status'] as String,
      visibility: json['visibility'] as String,
      hostUid: json['hostUid'] as String,
      guestUid: json['guestUid'] as String?,
      participants: (json['participants'] as List? ?? []).map((item) => GameSessionParticipantModel.fromJson(Map<String, dynamic>.from(item as Map),)).toList(),
      invitation: json['invitation'] == null ? null : GameSessionInvitationModel.fromJson(Map<String, dynamic>.from(json['invitation'] as Map)),
      gameState: json['gameState'] == null ? null : GameStateModel.fromJson(Map<String, dynamic>.from(json['gameState'] as Map), gameType: json['gameType'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
      startedAt: _date(json['startedAt']),
      finishedAt: _date(json['finishedAt']),
      expiresAt: _date(json['expiresAt']),
      rematch: json['rematch'] == null ? null : GameSessionRematchModel.fromJson(Map<String, dynamic>.from(json['rematch'] as Map)),
    );
  }

  static DateTime? _date(dynamic value) {
    if (value == null) return null;
    return DateTime.parse(value as String).toUtc();
  }
}
