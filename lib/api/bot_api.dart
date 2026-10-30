import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/services/network/chatify_api_client.dart';
import '../features/bot/models/bot_model.dart';
import '../features/chat/models/mention_data_model.dart';

class BotApi {
  /// -- .
  static final ChatifyApiClient client = ChatifyApiClient(baseUrl: const String.fromEnvironment('CHATIFY_API_BASE_URL', defaultValue: 'https://api.phocherry.ru/bot-api'));

  /// -- Accessing cloud Firestore Database.
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// -- .
  static CollectionReference<Map<String, dynamic>> get bots => firestore.collection('Bots');

  /// -- .
  static Map<String, dynamic> _asMap(dynamic value, String message) {
    if (value is! Map) {
      throw FormatException(message);
    }

    return Map<String, dynamic>.from(value);
  }

  /// -- .
  static Future<void> addBotUser(String botId) async {
    await client.post('/bots/$botId/add-user');
  }

  /// -- .
  static CollectionReference<Map<String, dynamic>> get botUsers => firestore.collection('BotUsers');

  /// -- .
  static Future<bool> hasBotChat(String botId, String userId) async {
    final doc = await firestore.collection('BotUsers').doc('${botId}_$userId').get();

    return doc.exists;
  }

  ///******************* Bot Related APIs *******************
  /// -- Retrieves the system MasterBot from Node.js API.
  static Future<BotModel?> getMasterBot() async {
    final response = await client.get('/system/master-bot');
    final data = response['bot'];

    if (data == null) return null;

    return BotModel.fromMap(_asMap(data, 'Некорректные данные MasterBot.'));
  }

  /// -- .
  static Future<BotModel?> getBotById(String botId) async {
    final response = await client.get('/bots/$botId');
    final data = response['bot'];

    if (data == null) return null;

    return BotModel.fromMap(_asMap(data, 'Сервер вернул некорректные данные бота.'));
  }

  /// -- .
  static Future<String> createBot(BotModel bot) async {
    final data = <String, dynamic>{
      'name': bot.name,
      'username': bot.username,
      'description': bot.description,
      'type': bot.type.name,
      'avatar': bot.avatar,
    };

    final response = await client.post('/bots', body: data);
    final createdBot = _asMap(response['bot'], 'Сервер не вернул созданного бота.');

    final id = createdBot['id'];

    if (id is! String || id.isEmpty) {
      throw const FormatException('Сервер не вернул ID созданного бота.');
    }

    return id;
  }

  /// -- .
  static Future<BotModel?> getBot(String botId) async {
    final response = await client.get('/bots/$botId');
    final data = response['bot'];

    if (data == null) return null;

    return BotModel.fromMap(_asMap(data, 'Сервер вернул некорректные данные бота.'));
  }

  /// -- .
  static Future<List<BotModel>> getUserBots(String ownerId) async {
    final response = await client.get('/bots');
    final data = response['bots'];

    if (data is! List) {
      throw const FormatException('Сервер вернул некорректный список ботов.');
    }

    return data.map((item) {
      return BotModel.fromMap(_asMap(item, 'Сервер вернул некорректные данные бота.'));
    }).toList();
  }

  /// -- .
  static Stream<List<BotModel>> watchUserBots(String ownerId) {
    return bots.where('ownerId', isEqualTo: ownerId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return BotModel.fromMap({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();
    });
  }

  /// -- .
  static Future<void> updateBot(BotModel bot) async {
    final data = Map<String, dynamic>.from(bot.toMap())
      ..remove('id')
      ..remove('ownerId')
      ..remove('ownerType')
      ..remove('role')
      ..remove('isVerified')
      ..remove('isSystem')
      ..remove('createdAt');

    await client.patch('/bots/${bot.id}', body: data);
  }

  /// -- .
  static Future<void> deleteBot(String botId) async {
    await client.delete('/bots/$botId');
  }

  /// -- .
  static Future<String> sendBotMessage(String botId, String text, {List<MentionDataModel>? mentions, String? replyToMessageId}) async {
    final response = await client.post('/bots/$botId/chat', body: {'message': text, 'mentions': mentions});
    final message = response['message'];

    if (message is! String) {
      throw const FormatException('Сервер не вернул ответ бота.');
    }

    return message;
  }

  /// -- .
  static Future<List<BotModel>> getBotChat(String userId) async {
    final snapshot = await botUsers.where('userId', isEqualTo: userId).get();

    if (snapshot.docs.isEmpty) {
      return [];
    }

    final botIds = snapshot.docs.map((doc) => doc.data()['botId']).whereType<String>().toSet().toList();

    if (botIds.isEmpty) {
      return [];
    }

    final botDocs = await Future.wait(botIds.map((botId) => bots.doc(botId).get()));

    return botDocs.where((doc) => doc.exists && doc.data() != null).map((doc) => BotModel.fromMap({...doc.data()!, 'id': doc.id})).toList();
  }
}
