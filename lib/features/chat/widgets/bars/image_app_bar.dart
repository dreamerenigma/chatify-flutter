import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../api/apis.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/helper/date_util.dart';
import '../../../calls/widgets/popups/items/app_popup_menu_item.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';

class ImageAppBar extends StatefulWidget implements PreferredSizeWidget {
  final UserModel user;
  final MessageModel message;
  final bool isAlbum;
  final int imageCount;

  const ImageAppBar({
    super.key,
    required this.user,
    required this.message,
    this.isAlbum = false,
    this.imageCount = 1,
  });

  @override
  ImageAppBarState createState() => ImageAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class ImageAppBarState extends State<ImageAppBar> {
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: 0,
      elevation: 0,
      backgroundColor: ChatifyColors.nightGrey.withValues(alpha: 0.5),
      title: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            APIs.me.id == widget.user.id ? 'Вы' : widget.user.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: ChatifyColors.white, fontSize: 17, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 3),
          Text(
            widget.isAlbum && widget.imageCount > 1 ? '${widget.imageCount} фото' : DateUtil.getEventDateTimeShort(context: context, timestamp: widget.message.sent),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: ChatifyColors.borderSecondary, fontSize: 13, fontWeight: FontWeight.w400),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, size: 25, color: ChatifyColors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      actions: widget.isAlbum
        ? []
        : [
            IconButton(
              icon: Icon(Icons.file_download_outlined, size: 25, color: ChatifyColors.white),
              onPressed: () {
                setState(() {
                  isFavorite = !isFavorite;
                });
              },
            ),
            SizedBox(width: 8),
            SvgPicture.asset(ChatifyVectors.arrowBendDoubleUpRight, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn)),
            SizedBox(width: 18),
            SvgPicture.asset(ChatifyVectors.statusAdd, width: 27, height: 27, colorFilter: ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn)),
            TooltipTheme(
              data: TooltipThemeData(decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, borderRadius: BorderRadius.circular(8))),
              child: Theme(
                data: Theme.of(context).copyWith(splashColor: ChatifyColors.darkerGrey, highlightColor: ChatifyColors.darkerGrey, hoverColor: ChatifyColors.darkerGrey),
                child: PopupMenuButton<int>(
                  tooltip: S.of(context).more,
                  position: PopupMenuPosition.under,
                  offset: const Offset(-8, 0),
                  menuPadding: const EdgeInsets.symmetric(vertical: 4),
                  constraints: const BoxConstraints(minWidth: 0, maxWidth: 200),
                  icon: const Icon(Icons.more_vert_rounded, size: 25),
                  color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.pressed)) {
                        return context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.lightGrey;
                      }

                      return ChatifyColors.transparent;
                    }),
                    shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    overlayColor: WidgetStateProperty.all(ChatifyColors.softNight.withAlpha((0.1 * 255).toInt())),
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 1,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        icon: Icon(Icons.edit_outlined, size: 23, color: ChatifyColors.darkGrey),
                        text: S.of(context).change,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 2,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        icon: Icon(Icons.share_outlined, size: 23, color: ChatifyColors.darkGrey),
                        text: S.of(context).share,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 3,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        icon: Icon(Icons.star_border_rounded, size: 25, color: ChatifyColors.darkGrey),
                        text: 'В Избранное',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 4,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        icon: SvgPicture.asset(ChatifyVectors.messageOutline, width: 23, height: 23, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                        text: S.of(context).showInChat,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 5,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        icon: SvgPicture.asset(ChatifyVectors.sticker, width: 23, height: 23, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                        text: 'Создать стикер',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem<int>(
                      enabled: false,
                      padding: EdgeInsets.zero,
                      height: 0,
                      child: CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 2, bottom: 2, color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.buttonDisabled),
                    ),
                    PopupMenuItem(
                      value: 6,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        icon: Icon(FluentIcons.delete_24_regular, size: 23, color: ChatifyColors.darkGrey),
                        text: S.of(context).delete,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem<int>(
                      enabled: false,
                      padding: EdgeInsets.zero,
                      height: 0,
                      child: CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 2, bottom: 2, color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.buttonDisabled),
                    ),
                    PopupMenuItem<int>(
                      value: 7,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: S.of(context).more,
                        trailing: const Icon(Icons.arrow_right, size: 25, color: ChatifyColors.darkGrey),
                        onTap: () {
                          Navigator.pop(context);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!context.mounted) return;
                            _showMorePopupMenu(context);
                          });
                        },
                      ),
                    ),
                  ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showMorePopupMenu(BuildContext context) async {
    final selectedValue = await showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(MediaQuery.of(context).size.width - 255, kToolbarHeight + 25, 8, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      constraints: const BoxConstraints(minWidth: 255, maxWidth: 255),
      menuPadding: const EdgeInsets.symmetric(vertical: 4),
      color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
      items: [
        PopupMenuItem<int>(
          value: 8,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Все медиа',
            icon: SvgPicture.asset(ChatifyVectors.apps, width: 23, height: 23, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
            onTap: () => Navigator.pop(context, 8),
          ),
        ),
        PopupMenuItem<int>(
          value: 9,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Посмотреть в галерее',
            icon: Icon(Icons.collections_outlined, size: 23, color: ChatifyColors.darkGrey),
            onTap: () => Navigator.pop(context, 9),
          ),
        ),
        PopupMenuItem<int>(
          value: 10,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Установить как',
            icon: Icon(Icons.wallpaper, size: 23, color: ChatifyColors.darkGrey),
            trailing: const Icon(Icons.arrow_right, size: 25, color: ChatifyColors.darkGrey),
            onTap: () => Navigator.pop(context, 10),
          ),
        ),
      ],
    );

    if (!mounted || selectedValue == null) return;

    switch (selectedValue) {
      case 8:
        break;
      case 9:
        break;
      case 10:
        await _showSetAsPopupMenu(context);
        break;
    }
  }

  Future<void> _showSetAsPopupMenu(BuildContext context) async {
    final selectedValue = await showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(MediaQuery.of(context).size.width - 255, kToolbarHeight + 25, 8, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      constraints: const BoxConstraints(minWidth: 190, maxWidth: 190),
      menuPadding: const EdgeInsets.symmetric(vertical: 4),
      color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
      items: [
        PopupMenuItem<int>(
          value: 11,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Моё фото профиля',
            onTap: () => Navigator.pop(context, 11),
          ),
        ),
        PopupMenuItem<int>(
          value: 12,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Картинка группы',
            onTap: () => Navigator.pop(context, 12),
          ),
        ),
        PopupMenuItem<int>(
          value: 13,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Обои',
            onTap: () => Navigator.pop(context, 13),
          ),
        ),
      ],
    );

    if (!mounted || selectedValue == null) return;

    switch (selectedValue) {
      case 11:
        break;
      case 12:
        break;
      case 13:
        break;
    }
  }
}
