import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

void showClearAppDataDialog(BuildContext context) async {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.only(left: 20, right: 20, top: 15, bottom: 10),
        actionsPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        titlePadding: EdgeInsets.only(left: 25, right: 25, top: 20),
        title: Text('Очистить данные приложения', style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
        content: Text(
          'В результате этого действия будут удалены все ваши сообщения, файлы и информация Chatify на данном устройстве.',
          style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
        ),
        actions: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                  backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text('Отмена', style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                onPressed: () => Navigator.pop(dialogContext, false),
              ),
              SizedBox(width: 10),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: ChatifyColors.danger,
                  backgroundColor: ChatifyColors.danger.withAlpha((0.1 * 255).toInt()),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text('Очистить данные', style: TextStyle(color: ChatifyColors.danger, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                onPressed: () => Navigator.pop(dialogContext, null),
              ),
            ],
          ),
        ],
      );
    },
  );
}
