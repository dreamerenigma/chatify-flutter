import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_vectors.dart';
import '../../../../calls/widgets/popups/items/app_popup_menu_item.dart';

class SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedChatsCount;
  final VoidCallback onClearSelection;
  final VoidCallback onDelete;
  final VoidCallback onMute;
  final VoidCallback onArchive;
  final VoidCallback? onPin;
  final bool isArchiveMode;
  final bool isPinned;
  final bool isMuted;
  final bool isNewsletterMode;
  final bool isCommunityMode;
  final bool isSupportMode;
  final bool isInfoAppMode;

  const SelectionAppBar({
    super.key,
    required this.selectedChatsCount,
    required this.onClearSelection,
    required this.onDelete,
    required this.onMute,
    required this.onArchive,
    this.onPin,
    this.isArchiveMode = false,
    this.isPinned = false,
    this.isMuted = false,
    this.isNewsletterMode = false,
    this.isCommunityMode = false,
    this.isSupportMode = false,
    this.isInfoAppMode = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      elevation: 0,
      leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, size: 25), onPressed: () => onClearSelection()),
      backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
      title: Row(
        children: [
          const SizedBox(width: 16),
          Text('$selectedChatsCount', style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
          const Spacer(),
          const SizedBox(width: 21),
          if (!isNewsletterMode && !isCommunityMode) ...[
            if (onPin != null)
              IconButton(
                onPressed: onPin,
                icon: isPinned ? SvgPicture.asset(ChatifyVectors.unpin, width: 24, height: 24, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.white, BlendMode.srcIn)) : Icon(BootstrapIcons.pin, size: 24),
              ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(FluentIcons.delete_24_regular, size: 24),
            ),
            IconButton(
              onPressed: onMute,
              icon: Icon(isMuted ? Icons.notifications_none_rounded : Icons.notifications_off_outlined, size: 24),
            ),
          ],
          IconButton(
            onPressed: onArchive,
            icon: Icon(isArchiveMode ? Icons.unarchive_outlined : Icons.archive_outlined, size: 24),
          ),
          TooltipTheme(
            data: TooltipThemeData(decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, borderRadius: BorderRadius.circular(8))),
            child: Theme(
              data: Theme.of(context).copyWith(splashColor: ChatifyColors.darkerGrey, highlightColor: ChatifyColors.darkerGrey, hoverColor: ChatifyColors.darkerGrey),
              child: PopupMenuButton<int>(
                tooltip: S.of(context).more,
                position: PopupMenuPosition.under,
                offset: const Offset(-8, 0),
                menuPadding: EdgeInsets.symmetric(vertical: 4),
                constraints: const BoxConstraints(minWidth: 0, maxWidth: 295),
                icon: const Icon(Icons.more_vert_rounded, size: 25),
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
                color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
                itemBuilder: (context) => [
                  if (isNewsletterMode) ...[
                    PopupMenuItem(
                      value: 10,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Отключить рассылку',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 11,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Данные о рассылке',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ] else if (isCommunityMode) ...[
                    PopupMenuItem(
                      value: 12,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Покинуть сообщество',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 13,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Данные о сообществе',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ] else ...[
                    PopupMenuItem(
                      value: 1,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: S.of(context).addChatIconScreen,
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    if (!isSupportMode && !isInfoAppMode)
                      PopupMenuItem(
                        value: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AppPopupMenuItem(
                          text: 'Просмотр контакта',
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    PopupMenuItem(
                      value: 3,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Пометить как непрочитанное',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 4,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Выбрать все',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 5,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Закрыть чат',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 6,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Добавить в избранное',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 7,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Добавить в список',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      value: 8,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AppPopupMenuItem(
                        text: 'Очистить чат',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    if (!isSupportMode)
                      PopupMenuItem(
                        value: 9,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AppPopupMenuItem(
                          text: 'Заблокировать',
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
