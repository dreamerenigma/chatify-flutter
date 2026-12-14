import 'package:getxify/getxify.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/constants/app_keys.dart';

class ChatDraftController extends GetxController {
  final RxMap<String, String> drafts = <String, String>{}.obs;
  late final Future<void> draftsLoaded = _loadDrafts();
  SharedPreferences? _prefs;

  Future<void> _loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;

    final loadedDrafts = <String, String>{};

    for (final key in prefs.getKeys()) {
      if (!key.startsWith(AppKeys.prefix)) continue;

      final chatId = key.substring(AppKeys.prefix.length);
      final text = prefs.getString(key);

      if (text != null && text.trim().isNotEmpty) {
        loadedDrafts[chatId] = text;
      }
    }

    drafts.addAll(loadedDrafts);
  }

  String getDraft(String chatId) {
    return drafts[chatId] ?? '';
  }

  Future<void> saveDraft(String chatId, String text) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final key = '${AppKeys.prefix}$chatId';

    if (text.trim().isEmpty) {
      drafts.remove(chatId);
      await prefs.remove(key);
    } else {
      drafts[chatId] = text;
      await prefs.setString(key, text);
    }
  }

  Future<void> clearDraft(String chatId) async {
    drafts.remove(chatId);

    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.remove('${AppKeys.prefix}$chatId');
  }
}

