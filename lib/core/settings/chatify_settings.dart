import 'package:material_ui/material_ui.dart';
import 'package:get_storage/get_storage.dart';
import '../../utils/constants/app_keys.dart';

class ChatifySettings {

  static final GetStorage _box = GetStorage();
  static final ValueNotifier<bool> showChatifyAIButton = ValueNotifier<bool>(true);

  /// -- Loading settings from local storage.
  static void load() {
    showChatifyAIButton.value = _box.read<bool>(AppKeys.showChatifyAIButtonKey) ?? true;
  }

  /// -- Modify and save the setting.
  static Future<void> setShowChatifyAIButton(bool value) async {
    showChatifyAIButton.value = value;

    await _box.write(AppKeys.showChatifyAIButtonKey, value);
  }
}
