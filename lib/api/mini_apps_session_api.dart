import 'package:chatify/config/config.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/mini_apps/models/game_session_model.dart';

class MiniAppsSessionApi {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: '${Config.miniAppsBaseUrl}/api/v1',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    ),
  );

  static Future<Options> _authorizedOptions() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not authenticated.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Failed to retrieve Firebase ID token.');
    }

    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  static GameSessionModel _parseSession(dynamic response) {
    if (response is! Map<String, dynamic> || response['success'] != true || response['session'] is! Map) {
      throw Exception('Invalid game session response.');
    }

    return GameSessionModel.fromJson(Map<String, dynamic>.from(response['session'] as Map));
  }

  /// Create a Tic Tac Toe session.
  static Future<GameSessionModel> createSession({required String visibility, String? invitedUid}) async {
    final response = await _dio.post(
      '/sessions',
      data: {'gameType': 'tic-tac-toe', 'visibility': visibility, if (invitedUid != null) 'invitedUid': invitedUid},
      options: await _authorizedOptions(),
    );

    return _parseSession(response.data);
  }

  /// Get a session by ID.
  static Future<GameSessionModel> getSession(String sessionId) async {
    final response = await _dio.get('/sessions/$sessionId', options: await _authorizedOptions());

    return _parseSession(response.data);
  }

  /// Join an existing session.
  static Future<GameSessionModel> joinSession(String sessionId) async {
    final response = await _dio.post('/sessions/$sessionId/join', options: await _authorizedOptions());

    return _parseSession(response.data);
  }

  /// Cancel a pending session.
  static Future<GameSessionModel> cancelSession(String sessionId) async {
    final response = await _dio.post('/sessions/$sessionId/cancel', options: await _authorizedOptions());

    return _parseSession(response.data);
  }

  /// Make a Tic Tac Toe move.
  static Future<GameSessionModel> makeMove({required String sessionId, required int position}) async {
    if (position < 0 || position > 8) {
      throw ArgumentError.value(position, 'position');
    }

    final response = await _dio.post('/sessions/$sessionId/moves', data: {'position': position}, options: await _authorizedOptions());

    return _parseSession(response.data);
  }

  /// Request a rematch.
  static Future<GameSessionModel> requestRematch(String sessionId) async {
    final response = await _dio.post('/sessions/$sessionId/rematch', options: await _authorizedOptions());

    return _parseSession(response.data);
  }

  /// Accept or decline a rematch.
  static Future<({GameSessionModel session, GameSessionModel? rematchSession})> respondRematch({required String sessionId, required bool accept}) async {
    final response = await _dio.post('/sessions/$sessionId/rematch/respond', data: {'accept': accept}, options: await _authorizedOptions());

    final data = response.data;

    if (data is! Map<String, dynamic> || data['success'] != true || data['session'] is! Map) {
      throw Exception('Invalid rematch response.');
    }

    return (session: GameSessionModel.fromJson(Map<String, dynamic>.from(data['session'] as Map)),
    rematchSession: data['rematchSession'] == null ? null : GameSessionModel.fromJson(Map<String, dynamic>.from(data['rematchSession'] as Map)));
  }
}
