import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class AiHttpClient extends http.BaseClient {
  final http.Client _inner;
  final FirebaseAuth _auth;

  AiHttpClient({http.Client? inner, FirebaseAuth? auth})  : _inner = inner ?? http.Client(), _auth = auth ?? FirebaseAuth.instance;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Пользователь не авторизован');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Не удалось получить Firebase ID Token');
    }

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    });

    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
  }
}
