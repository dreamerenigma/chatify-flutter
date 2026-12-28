import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:chatify/core/services/firebase/firebase_token_service.dart';
import 'package:http/http.dart' as http;

class MiniAppApiService {
  MiniAppApiService({FirebaseTokenService? tokenService, http.Client? client})  : _tokenService = tokenService ?? FirebaseTokenService(), _client = client ?? http.Client();

  final FirebaseTokenService _tokenService;
  final http.Client _client;

  // Android Emulator: http://10.0.2.2:3007
  // Windows: http://localhost:3007
  // Physical device: http://192.168.0.100:3007
  static const String baseUrl = 'http://192.168.0.100:3007';

  Future<Map<String, dynamic>> getMiniApps() async {
    log('[API 1] Requesting Firebase token...');

    final token = await _tokenService.getIdToken();

    log('[API 2] Firebase token received: ${token.isNotEmpty}');

    final uri = Uri.parse('$baseUrl/api/v1/apps');

    log('[API 3] Request URL: $uri');
    log('[API 4] Sending HTTP request...');

    try {
      final response = await _client.get(
        uri,
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json', 'Accept': 'application/json'}).timeout(const Duration(seconds: 15),
      );

      log('[API 5] HTTP Status: ${response.statusCode}');
      log('[API 6] Response: ${response.body}');

      dynamic data;

      try {
        data = jsonDecode(response.body);
      } on FormatException catch (error) {
        log('[API ERROR] Invalid JSON: ${error.message}');
        log('[API ERROR] Response body: ${response.body}');

        throw Exception('Backend returned invalid JSON. HTTP ${response.statusCode}');
      }

      if (response.statusCode != 200) {
        throw Exception(data is Map ? data['message'] ?? 'Failed to load Mini Apps' : 'Failed to load Mini Apps');
      }

      if (data is! Map<String, dynamic>) {
        throw Exception('Unexpected Mini Apps API response format.');
      }

      return data;
    } on TimeoutException {
      log('[API ERROR] Mini Apps API request timed out.');
      rethrow;
    } catch (error, stackTrace) {
      log('[API ERROR] $error', error: error, stackTrace: stackTrace);
      rethrow;
    }
  }
}
