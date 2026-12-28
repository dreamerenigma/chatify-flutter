import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/generated/l10n/l10n.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

void showDeleteUsernameDialog(BuildContext context, {VoidCallback? onDelete, VoidCallback? onMoreDetails}) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(20),
        backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 36, color: ChatifyColors.danger),
            const SizedBox(height: 16),
            Text('Удалить имя пользователя?', textAlign: TextAlign.center, style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
            const SizedBox(height: 16),
            Text(
              'Если вы продолжите, ваш номер телефона будет виден в текущих чатах и во время звонков',
              textAlign: TextAlign.start,
              style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.4),
                children: [
                  const TextSpan(text: 'Удаленные имена пользователей могут занять другие пользователи. '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: onMoreDetails,
                      child: Text(
                        'Подробнее',
                        style: TextStyle(color: ChatifyColors.blue, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, decoration: TextDecoration.none),
                      ),
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.start,
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 16),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
              backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text(
              S.of(context).cancel,
              style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: ChatifyColors.danger,
              backgroundColor: ChatifyColors.danger.withAlpha((0.1 * 255).toInt()),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text(S.of(context).delete, style: TextStyle(color: ChatifyColors.danger, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
          ),
        ],
      );
    },
  );
}
