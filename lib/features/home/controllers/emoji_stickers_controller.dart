import 'package:getxify/getxify.dart';

class EmojiStickersController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final RxInt panelSelectedIndex = 0.obs;
  final RxList<String> recentEmojis = <String>[].obs;
  final RxList<String> selectedCategory = <String>[].obs;
  final RxnString selectedEmojiInRow = RxnString(null);
  final RxnString selectedEmojiInCategory = RxnString(null);

  void addRecentEmoji(String emoji) {
    recentEmojis.remove(emoji);
    recentEmojis.insert(0, emoji);

    if (recentEmojis.length > 50) {
      recentEmojis.removeLast();
    }
  }

  void selectEmojiInRow(String emoji) {
    selectedEmojiInCategory.value = null;
    selectedEmojiInRow.value = emoji;
  }

  void selectEmojiInCategory(String emoji) {
    selectedEmojiInRow.value = null;
    selectedEmojiInCategory.value = emoji;
  }
}
