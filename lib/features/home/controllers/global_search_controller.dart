import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../api/search_api.dart';
import '../models/global_search_result_model.dart';

class GlobalSearchController extends ChangeNotifier {
  bool isLoading = false;
  String query = '';
  String? error;
  Timer? _debounce;
  List<GlobalSearchResultModel> results = [];

  void search(String value) {
    query = value.trim();
    _debounce?.cancel();

    if (query.length < 2) {
      results = [];
      isLoading = false;
      error = null;
      notifyListeners();
      return;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    _debounce = Timer(const Duration(milliseconds: 350), _performSearch);
  }

  Future<void> _performSearch() async {
    final requestedQuery = query;

    try {
      final found = await SearchApi.search(requestedQuery);

      if (requestedQuery != query) return;

      results = found;
      error = null;
    } catch (e) {
      if (requestedQuery != query) return;

      error = 'Не удалось выполнить поиск';
      results = [];
    } finally {
      if (requestedQuery == query) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  void clear() {
    _debounce?.cancel();
    query = '';
    results = [];
    isLoading = false;
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
