import 'package:chatify/features/channel/widgets/dialogs/items/channel_info_item.dart';
import 'package:chatify/features/channel/widgets/preferences/channel_preferences.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../core/enums/custom_scale_button_type.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../chat/models/user_model.dart';
import '../../../utils/widgets/buttons/custom_scale_button.dart';
import '../../screens/create_channel_screen.dart';

Future<bool?> showCreateChannelBottomSheet(
  BuildContext context,
  UserModel user, {
  String? buttonText,
  String? titleText,
  bool showLearnMore = false,
  VoidCallback? onLearnMore,
  List<ChannelInfoItem>? infoItems,
  VoidCallback? onPrimaryAction,
  String? secondaryButtonText,
  VoidCallback? onSecondaryAction,
  bool showHeaderImage = true,
  double maxHeightFactor = 0.95,
  bool showCloseButton = false,
}) async {
  final hasSeenIntro = await ChannelPreferences.hasSeenIntro();

  if (!context.mounted) return null;

  if (hasSeenIntro) {
    return Navigator.push<bool>(context, createPageRoute(CreateChannelScreen(user: user)));
  }

  final items = infoItems ?? [
    const ChannelInfoItem(
      icon: Icons.public_outlined,
      title: 'Любой пользователь может найти ваш канал',
      description:
      'Каналы находятся в общем доступе, поэтому любой пользователь может их найти и просмотреть историю действий за последние 30 дней.',
    ),
    const ChannelInfoItem(
      svgAsset: ChatifyVectors.eyeOff,
      title: 'Люди видят ваш канал, а не вас',
      description:
      'Подписчики не видят ваши номера телефона, картинку профиля и имя, но эта информация видна другим админам.',
    ),
    ChannelInfoItem(
      icon: Icons.shield_outlined,
      title: 'Вы несёте ответственность за свой канал',
      description: '',
      richDescription: TextSpan(
        text: 'Ваш канал должен отвечать нашим',
        style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, height: 1.4),
        children: [
          WidgetSpan(
            child: GestureDetector(
              onTap: () {},
              child: const Text(' правилам ', style: TextStyle(color: ChatifyColors.lightBlueLink, fontSize: 15, decoration: TextDecoration.none)),
            ),
          ),
          const TextSpan(text: 'и будет проверяться на соответствие им.'),
        ],
      ),
    ),
  ];

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    enableDrag: true,
    isDismissible: true,
    showDragHandle: false,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor),
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(26))),
    builder: (sheetContext) {
      return Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 25, right: 25, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
            child: StatefulBuilder(
              builder: (sheetContext, setState) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 12),
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.grey, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: NoGlowScrollBehavior(),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(left: 20, right: 20),
                          child: Column(
                            children: [
                              const SizedBox(height: 15),
                              if (showHeaderImage) ...[
                                SvgPicture.asset(ChatifyVectors.createChannel, width: 110, height: 110),
                                const SizedBox(height: 25),
                              ],
                              Text(
                                titleText ?? 'Создайте канал с неограниченным количеством подписчиков',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400),
                              ),
                              const SizedBox(height: 25),
                              ...items.map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 18),
                                child: _buildChannelInfoItem(
                                  context: sheetContext,
                                  icon: item.icon,
                                  svgAsset: item.svgAsset,
                                  title: item.title,
                                  description: item.description,
                                  richDescription: item.richDescription,
                                ),
                              )),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.only(left: 25, right: 25, top: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: CustomScaleButton(
                              onPressed: () async {
                                await ChannelPreferences.markIntroAsShown();

                                if (!sheetContext.mounted) return;

                                final result = await Navigator.push<bool>(context, createPageRoute(CreateChannelScreen(user: user)));

                                if (context.mounted) {
                                  Navigator.pop(context, result);
                                }
                              },
                              type: CustomScaleButtonType.filled,
                              label: Text(buttonText ?? S.of(context).next, style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                            ),
                          ),
                          if (showLearnMore) ...[
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: onLearnMore,
                              style: TextButton.styleFrom(foregroundColor: ChatifyColors.darkGrey, overlayColor: ChatifyColors.transparent, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
                              child: Text(
                                'Узнать больше',
                                style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, decoration: TextDecoration.none),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (showCloseButton)
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(sheetContext),
                icon: const Icon(Icons.close_rounded, size: 25),
                color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey,
                splashColor: ChatifyColors.transparent,
                highlightColor: ChatifyColors.transparent,
                tooltip: 'Закрыть',
              ),
            ),
        ],
      );
    }
  );
}

Widget _buildChannelInfoItem({
  required BuildContext context,
  required String title,
  required String description,
  IconData? icon,
  String? svgAsset,
  InlineSpan? richDescription,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SizedBox(
        width: 25,
        height: 25,
        child: Center(
          child: icon != null
            ? Icon(icon, size: 25, color: ChatifyColors.darkGrey)
            : SvgPicture.asset(svgAsset!, width: 25, height: 25, colorFilter: const ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
        ),
      ),
      const SizedBox(width: 25),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            const SizedBox(height: 5),
            richDescription != null ? RichText(text: richDescription) : Text(description, style: const TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, height: 1.4)),
          ],
        ),
      ),
    ],
  );
}
