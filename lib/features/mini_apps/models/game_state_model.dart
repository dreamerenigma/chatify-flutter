class GameStateModel {
  final String gameType;
  final Map<String, dynamic> data;

  const GameStateModel({
    required this.gameType,
    required this.data,
  });

  factory GameStateModel.fromJson(Map<String, dynamic> json, {required String gameType}) {
    return GameStateModel(
      gameType: gameType,
      data: Map<String, dynamic>.from(json),
    );
  }
}