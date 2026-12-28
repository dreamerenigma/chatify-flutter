import 'package:firebase_auth/firebase_auth.dart';

class FirebaseTokenService {
  FirebaseTokenService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Получение Firebase ID Token текущего пользователя.
  Future<String> getIdToken({bool forceRefresh = false}) async {
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      throw StateError('User is not authenticated');
    }

    final token = await currentUser.getIdToken(forceRefresh);

    if (token == null || token.isEmpty) {
      throw StateError('Failed to retrieve Firebase ID Token');
    }

    return token;
  }
}
