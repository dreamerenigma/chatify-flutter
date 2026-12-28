import 'dart:io';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/platforms/platform_utils.dart';
import '../../../bot/models/bot_model.dart';
import '../../../chat/models/user_model.dart';
import '../../../home/widgets/dialogs/bot_info_dialog.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../screens/bot_chat_screen.dart';

class BotCard extends StatefulWidget {
  final BotModel bot;
  final UserModel user;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final ValueChanged<BotModel>? onBotSelected;

  const BotCard({
    super.key,
    required this.bot,
    required this.user,
    required this.isSelected,
    this.onTap,
    this.isSelectionMode = false,
    this.onBotSelected,
  });

  @override
  State<BotCard> createState() => _BotCardState();
}

class _BotCardState extends State<BotCard> {
  bool isLongPressed = false;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = widget.bot.avatar != null && widget.bot.avatar!.isNotEmpty;
    final subtitle = widget.bot.description.isNotEmpty ? widget.bot.description : '@${widget.bot.username}';

    return Card(
      margin: EdgeInsets.only(left: Platform.isWindows ? 16 : 8, right: Platform.isWindows ? 15 : 8, bottom: 6),
      elevation: isWindows ? widget.isSelected ? 2 : 0.5 : widget.isSelected ? 2 : 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
      child: GestureDetector(
        onSecondaryTapDown: (details) {},
        onLongPress: () {
          if (!isWindows) {
            widget.onBotSelected?.call(widget.bot);
          } else {
            setState(() {
              isLongPressed = true;
            });
          }
        },
        onLongPressUp: () {
          if (isWindows) {
            setState(() {
              isLongPressed = false;
            });
          }
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: isWindows
              ? isLongPressed || widget.isSelected
                ? context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.5 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.5 * 255).toInt())
                : context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightBackground
              : widget.isSelected
                ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt())
                : context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightBackground,
          ),
          child: InkWell(
            mouseCursor: SystemMouseCursors.basic,
            borderRadius: BorderRadius.circular(15),
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {
              if (widget.isSelectionMode) {
                widget.onBotSelected?.call(widget.bot);
                return;
              }

              if (isWindows) {
                widget.onBotSelected?.call(widget.bot);
              } else {
                Navigator.push(context, createPageRoute(BotChatScreen(bot: widget.bot, user: widget.user)));
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.centerRight,
                    clipBehavior: Clip.none,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => BotInfoDialog(bot: widget.bot, title: widget.bot.name, imageAsset: ChatifyVectors.masterBot, containerColor: ChatifyColors.blue),
                          );
                        },
                        child: CircleAvatar(
                          radius: 23,
                          backgroundColor: ChatifyColors.blue,
                          backgroundImage:
                          hasAvatar ? NetworkImage(widget.bot.avatar!) : null,
                          child: hasAvatar ? null : SvgPicture.asset(ChatifyVectors.masterBot, width: 35, height: 35, colorFilter: ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                        ),
                      ),
                      if (!isWindows && widget.isSelected)
                        Positioned(
                          bottom: -3,
                          right: -2,
                          child: Container(
                            width: 23,
                            height: 23,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorsController.getColor(colorsController.selectedColorScheme.value),
                              border: Border.all(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, width: 1.5),
                            ),
                            child: const Icon(Icons.check_rounded, size: 16, color: ChatifyColors.black),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(widget.bot.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                            const SizedBox(width: 5),
                            SvgPicture.asset(ChatifyVectors.starburstCheck, width: 16, height: 16, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

