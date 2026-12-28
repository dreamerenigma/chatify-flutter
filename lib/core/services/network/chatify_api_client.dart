import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class ChatifyApiClient {
  ChatifyApiClient({required this.baseUrl, required this.authProvider, http.Client? client}) : _client = client ?? http.Client();

  final String baseUrl;
  final FirebaseAuth Function() authProvider;
  final http.Client _client;

  Future<Map<String, dynamic>> get(String path) async {
    return _request('GET', path);
  }

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) async {
    return _request('POST', path, body: body);
  }

  Future<Map<String, dynamic>> patch(String path, {required Map<String, dynamic> body}) async {
    return _request('PATCH', path, body: body);
  }

  Future<Map<String, dynamic>> delete(String path) async {
    return _request('DELETE', path);
  }

  Future<Map<String, dynamic>> _request(String method, String path, {Map<String, dynamic>? body}) async {
    final user = authProvider().currentUser;

    if (user == null) {
      throw Exception('Пользователь не авторизован.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Не удалось получить Firebase ID Token.');
    }

    final uri = Uri.parse('$baseUrl$path');

    final response = switch (method) {
      'GET' => await _client.get(uri, headers: _headers(token)),
      'POST' => await _client.post(uri, headers: _headers(token), body: jsonEncode(body ?? {})),
      'PATCH' => await _client.patch(uri, headers: _headers(token), body: jsonEncode(body ?? {})),
      'DELETE' => await _client.delete(uri, headers: _headers(token)),
      _ => throw UnsupportedError('HTTP-метод $method не поддерживается.'),
    };

    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded['message'] ?? decoded['error'] ?? 'Ошибка HTTP ${response.statusCode}';

      throw Exception(message);
    }

    return decoded;
  }

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  void dispose() {
    _client.close();
  }
}
