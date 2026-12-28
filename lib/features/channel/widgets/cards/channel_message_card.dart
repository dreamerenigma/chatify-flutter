import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:getxify/getxify.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../utils/constants/app_colors.dart';

class ChannelMessageCard extends StatelessWidget {
  final MessageModel message;

  const ChannelMessageCard({
    super.key,
    required this.message,
  });

  String _formatTime(BuildContext context) {
    final date = message.sent.toDate();

    return TimeOfDay.fromDateTime(date).format(context);
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white;
    final textColor = context.isDarkMode ? ChatifyColors.grey : ChatifyColors.black;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      color: backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(message.msg, style: TextStyle(color: textColor, fontSize: 15, height: 1.4)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(_formatTime(context), style: TextStyle(color: ChatifyColors.textSecondary, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400)),
                const Spacer(),
                if (message.reactions.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    children: message.reactions.entries.where((entry) => entry.value.isNotEmpty).map((entry) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey, borderRadius: BorderRadius.circular(20)),
                        child: Text('${entry.key} ${entry.value.length}', style: TextStyle(fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400)),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
