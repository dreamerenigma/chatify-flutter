import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/home/models/global_search_result_model.dart';

class SearchApi {
  /// -- Accessing cloud Firestore Database.
  static FirebaseFirestore firestore = FirebaseFirestore.instance;

  ///******************* Search Related APIs *******************
  /// -- Search.
  static Future<List<GlobalSearchResultModel>> search(String query) async {
    final normalized = query.trim().toLowerCase();

    if (normalized.isEmpty || normalized.length < 2) {
      return [];
    }

    log('[Search] query="$normalized"');

    try {
      final snapshot = await firestore
        .collection('global_search_index')
        .where('isSearchable', isEqualTo: true)
        .where('nameLower', isGreaterThanOrEqualTo: normalized)
        .where('nameLower', isLessThanOrEqualTo: '$normalized\uf8ff')
        .limit(30)
        .get();

      log('[Search] Prefix matches: ${snapshot.docs.length}');

      return snapshot.docs.map((doc) => GlobalSearchResultModel.fromJson(doc.data())).toList();
    } catch (e, stackTrace) {
      log('[Search] ERROR: $e');
      log('[Search] STACK: $stackTrace');
      rethrow;
    }
  }
}
