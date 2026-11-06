import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/services/network/chatify_api_client.dart';
import '../features/bot/models/bot_message_model.dart';
import '../features/bot/models/bot_model.dart';

class BotApi {
  /// -- Authentication.
  static FirebaseAuth auth = FirebaseAuth.instance;

  /// -- HTTP client for interacting with the Chatify server API.
  static final ChatifyApiClient client = ChatifyApiClient(baseUrl: const String.fromEnvironment('CHATIFY_API_BASE_URL', defaultValue: 'https://api.phocherry.ru/bot-api'));

  /// -- Accessing cloud Firestore Database.
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// -- Returns a reference to the collection of bots in Cloud Firestore (`Bots`).
  static CollectionReference<Map<String, dynamic>> get bots => firestore.collection('Bots');

  /// -- Converts the provided value into a `Map<String, dynamic>`.
  static Map<String, dynamic> _asMap(dynamic value, String message) {
    if (value is! Map) {
      throw FormatException(message);
    }

    return Map<String, dynamic>.from(value);
  }

  /// -- Adds the currently authorized user to the bot's list of users.
  static Future<void> addBotUser(String botId) async {
    await client.post('/bots/$botId/add-user');
  }

  /// -- Returns a reference to the collection of associations between bots and users in Cloud Firestore (`BotUsers`).
  static CollectionReference<Map<String, dynamic>> get botUsers => firestore.collection('BotUsers');

  /// -- Checks whether a connection exists between the specified bot and the user.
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

  /// -- Retrieves information about a bot using its identifier.
  static Future<BotModel?> getBotById(String botId) async {
    final response = await client.get('/bots/$botId');
    final data = response['bot'];

    if (data == null) return null;

    return BotModel.fromMap(_asMap(data, 'Сервер вернул некорректные данные бота.'));
  }

  /// -- Creates a new bot via the server-side API.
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

  /// -- Retrieves information about a bot using its identifier.
  static Future<BotModel?> getBot(String botId) async {
    final response = await client.get('/bots/$botId');
    final data = response['bot'];

    if (data == null) return null;

    return BotModel.fromMap(_asMap(data, 'Сервер вернул некорректные данные бота.'));
  }

  /// -- Retrieves a list of bots belonging to the specified user.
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

  /// -- Watches bots owned by the specified user.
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

  /// -- Updates an existing bot.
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

  /// -- Deletes a bot by its ID.
  static Future<void> deleteBot(String botId) async {
    await client.delete('/bots/$botId');
  }

  /// -- Sends a message to a bot and returns the created message.
  static Future<BotMessageModel> sendBotMessage(String botId, String text) async {
    final response = await client.post('/conversations/$botId/messages', body: {'text': text});

    final message = response['message'];

    if (message is! Map) {
      throw const FormatException('Сервер не вернул корректное сообщение.');
    }

    return BotMessageModel.fromMap(Map<String, dynamic>.from(message));
  }

  /// -- Retrieves bots the specified user has started a conversation with.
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

  /// -- Watches messages in the specified bot conversation.
  static Stream<List<BotMessageModel>> watchBotMessages(String botId, String userId) {
    return bots.doc(botId).collection('conversations').doc(userId).collection('messages').orderBy('createdAt', descending: false).snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return BotMessageModel.fromMap({...document.data(),'id': document.id});
      }).toList();
    });
  }

  /// -- .
  static Future<BotMessageModel> handleMyBotsCallback({required String botId, required String conversationId, required String messageId, required String callbackData}) async {
    final response = await client.post(
      '/conversations/mybots/callback',
      body: {
        'botId': botId,
        'conversationId': conversationId,
        'messageId': messageId,
        'callbackData': callbackData,
      },
    );

    final message = response['message'];

    if (response['status'] != 'ok' || message is! Map) {
      throw Exception(response['message']?.toString() ?? 'Не удалось обработать нажатие.');
    }

    return BotMessageModel.fromMap(Map<String, dynamic>.from(message));
  }
}
