import 'package:material_ui/material_ui.dart';
import '../../../bot/models/bot_model.dart';
import '../../../chat/models/user_model.dart';
import '../cards/bot_card.dart';

class BotList extends StatelessWidget {
  final List<BotModel> bots;
  final ValueChanged<BotModel> onBotSelected;
  final UserModel user;
  final bool isSelectionMode;
  final Set<String> selectedBotIds;

  const BotList({
    super.key,
    required this.bots,
    required this.onBotSelected,
    required this.user,
    this.isSelectionMode = false,
    this.selectedBotIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bots.length,
      itemBuilder: (context, index) {
        final bot = bots[index];

        return BotCard(
          key: ValueKey(bot.id),
          bot: bot,
          user: user,
          isSelectionMode: isSelectionMode,
          isSelected: selectedBotIds.contains(bot.id),
          onBotSelected: onBotSelected,
        );
      },
    );
  }
}