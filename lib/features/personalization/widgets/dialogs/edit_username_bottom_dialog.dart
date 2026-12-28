import 'package:chatify/api/apis.dart';
import 'package:chatify/features/personalization/screens/account/edit_username_screen.dart';
import 'package:chatify/features/personalization/widgets/dialogs/delete_username_dialog.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

void showEditUsernameBottomDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: ChatifyColors.transparent,
    isScrollControlled: true,
    showDragHandle: false,
    builder: (sheetContext) {
      final navigator = Navigator.of(sheetContext);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 14),
              Container(width: 36, height: 4, decoration: BoxDecoration(color: ChatifyColors.steelGrey, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 14),
              Text(
                'Изменить имя пользователя',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 20),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    navigator.pop();
                    Navigator.push(context, createPageRoute(EditUsernameScreen(user: APIs.me)));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 23, color: ChatifyColors.darkGrey),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Редактирование имени пользователя',
                            style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    navigator.pop();

                    showDeleteUsernameDialog(navigator.context);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        SvgPicture.asset(ChatifyVectors.delete, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.danger, BlendMode.srcIn)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text('Удалить имя пользователя', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, color: ChatifyColors.danger)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
