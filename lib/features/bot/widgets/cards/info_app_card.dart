import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/helper/date_util.dart';
import '../../../../utils/platforms/platform_utils.dart';
import '../../../home/widgets/dialogs/bot_info_dialog.dart';
import '../../../home/widgets/dialogs/edit_settings_chat_dialog.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../models/info_app_model.dart';
import '../../models/support_model.dart';
import '../../screens/info_app_chat_screen.dart';

class InfoAppCard extends StatefulWidget {
  final InfoAppModel infoApp;
  final SupportAppModel support;
  final ValueChanged<InfoAppModel> onInfoAppSelected;
  final ValueChanged<int>? onNavigateToTab;
  final bool isSelected;

  const InfoAppCard({
    super.key,
    required this.infoApp,
    required this.support,
    required this.isSelected,
    required this.onInfoAppSelected,
    this.onNavigateToTab,
  });

  @override
  State<InfoAppCard> createState() => _InfoAppCardState();
}

class _InfoAppCardState extends State<InfoAppCard> {
  bool isLongPressed = false;
  bool isSelected = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(left: isWindows ? 16 : 8, right: isWindows ? 15 : 8),
      elevation: isWindows ? widget.isSelected ? 2 : 0.5 : widget.isSelected ? 2 : 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: GestureDetector(
        onSecondaryTapDown: (details) {
          if (isWindows) {
            Future.delayed(Duration(milliseconds: 100), () {
              showEditSettingsChatDialog(context, details.globalPosition);
            });
          }
        },
        onLongPress: () {
          if (isWindows) {
            setState(() {
              isLongPressed = true;
            });
          } else {
            widget.onInfoAppSelected(widget.infoApp);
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
            splashFactory: NoSplash.splashFactory,
            mouseCursor: SystemMouseCursors.basic,
            borderRadius: BorderRadius.circular(15),
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {
              if (isWindows) {
                widget.onInfoAppSelected(widget.infoApp);
              } else {
                Navigator.push(context, createPageRoute(InfoAppChatScreen(infoApp: widget.infoApp, onNavigateToTab: widget.onNavigateToTab)));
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
                            builder: (_) => BotInfoDialog(
                              infoApp: widget.infoApp,
                              support: null,
                              isInfoApp: true,
                              title: 'Chatify',
                              imageAsset: ChatifyVectors.appLogoLight,
                              containerColor: ChatifyColors.greenSlate,
                            ),
                          );
                        },
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                          foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                          child: SvgPicture.asset(ChatifyVectors.logoApp, width: 28, height: 28, colorFilter: ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Text(
                                    widget.infoApp.name,
                                    style: TextStyle(fontSize: isWindows ? ChatifySizes.fontSizeSm : ChatifySizes.fontSizeMd, fontFamily: 'Helvetica', fontWeight: isWindows ? FontWeight.w400 : FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(width: 5),
                                  SvgPicture.asset(ChatifyVectors.starburstCheck, width: 16, height: 16, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
                                ],
                              ),
                            ),
                            Text(
                              DateUtil.getCommunityCreationDate(context: context, creationDate: widget.infoApp.createdAt, includeTime: true),
                              style: TextStyle(
                                fontSize: ChatifySizes.fontSizeLm,
                                color: isWindows ? context.isDarkMode ? ChatifyColors.grey : ChatifyColors.black : context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (widget.infoApp.lastMessage != null && widget.infoApp.lastMessage!.isNotEmpty)
                          Text(
                            widget.infoApp.lastMessage?.isNotEmpty == true ? widget.infoApp.lastMessage! : 'Официальный аккаунт Chatify',
                            style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
