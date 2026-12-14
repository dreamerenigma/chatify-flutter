import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../api/chat_api.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../models/user_model.dart';
import '../../models/message_model.dart';

void showDeleteRecipientMessageDialog(BuildContext context, List<int> messageIndices, List<MessageModel> list, UserModel user) {
  final isMultiple = messageIndices.length > 1;
  final title = isMultiple ? S.of(context).deleteMessages : '${S.of(context).deleteMessage}?';

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.darkGrey)),
        contentPadding: const EdgeInsets.only(left: 24, right: 24, top: 20, bottom: 10),
        actionsPadding: EdgeInsets.zero,
        backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                      backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    ),
                    child: Text(S.of(context).deleteFromAll, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextButton(
                    onPressed: () async {
                      Navigator.of(dialogContext).pop();

                      try {
                        await Future.wait(messageIndices.map((index) => ChatApi.deleteMessage(list[index])));
                      } catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).failedToDeleteMessage)));
                        }
                      }
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                      backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    ),
                    child: Text(S.of(context).deleteFromMe, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                      backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: Text(S.of(context).cancel, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

