import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../../api/chat_api.dart';
import '../../../../core/enums/chat_target_type.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../calls/widgets/popups/items/app_popup_menu_item.dart';
import '../../../chat/models/chat_theme_target.dart';
import '../../../chat/models/user_model.dart';
import '../../../personalization/screens/chats/theme_chat_screen.dart';
import '../../models/bot_model.dart';
import '../../models/info_app_model.dart';
import '../../models/support_model.dart';
import '../../screens/bot_info_screen.dart';
import '../../screens/info_app_info_screen.dart';
import '../../screens/support_info_screen.dart';

class BotAppBar extends StatefulWidget implements PreferredSizeWidget {
  final UserModel user;
  final SupportAppModel? support;
  final InfoAppModel? infoApp;
  final BotModel? bot;

  const BotAppBar({
    super.key,
    required this.user,
    this.support,
    this.infoApp,
    this.bot,
  });

  @override
  State<BotAppBar> createState() => BotAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(Platform.isWindows ? kToolbarHeight + 10 : kToolbarHeight + 4);
}

class BotAppBarState extends State<BotAppBar> with SingleTickerProviderStateMixin {
  bool showRealStatus = false;
  String? imagePath;

  String _formatUsersCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1).replaceAll('.', ',')} млн пользователей';
    }

    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll('.', ',')} тыс. пользователей';
    }

    return '$count ${_usersWord(count)}';
  }

  String _usersWord(int count) {
    final n = count.abs() % 100;
    final lastDigit = n % 10;

    if (n >= 11 && n <= 14) return 'пользователей';
    if (lastDigit == 1) return 'пользователь';
    if (lastDigit >= 2 && lastDigit <= 4) return 'пользователя';

    return 'пользователей';
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        showRealStatus = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return _buildAppBar(context);
  }

  Widget _buildAppBar(BuildContext context) {
    return Stack(
      children: [
        _buildSupportAppBar(context),
      ],
    );
  }

  Widget _buildSupportAppBar(BuildContext context) {
    final wallpaperKey = ChatApi.getConversationId(widget.user.id);

    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.grey))),
      child: AppBar(
        backgroundColor: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.lightGrey,
        surfaceTintColor: ChatifyColors.transparent,
        titleSpacing: -5,
        elevation: 0,
        leadingWidth: 55,
        title: _buildSupportInfo(context),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          PopupMenuButton<int>(
            tooltip: S.of(context).more,
            position: PopupMenuPosition.under,
            offset: const Offset(-8, 0),
            menuPadding: EdgeInsets.symmetric(vertical: 4),
            constraints: const BoxConstraints(minWidth: 0, maxWidth: 160),
            icon: const Icon(Icons.more_vert),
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
            onSelected: (value) {
              if (value == 5) {
                _showMorePopupMenu(context);

                return;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<int>(
                value: 1,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Поиск',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 2,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Без звука',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 3,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Тема чата',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, createPageRoute(ThemeChatScreen(imagePath: imagePath, target: ChatThemeTarget(id: widget.user.id, type: ChatTargetType.user), wallpaperKey: wallpaperKey)));
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 4,
                padding: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: ChatifyColors.transparent,
                    child: InkWell(
                      splashFactory: NoSplash.splashFactory,
                      borderRadius: BorderRadius.circular(ChatifySizes.inputFieldRadius),
                      splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.4 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.4 * 255).toInt()),
                      highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.4 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.4 * 255).toInt()),
                      hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.4 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.4 * 255).toInt()),
                      onTap: () {
                        Navigator.pop(context, 5);
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12, right: 6, top: 10, bottom: 10),
                        child: Row(
                          children: [
                            Expanded(child: Text(S.of(context).more, style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
                            Icon(Icons.arrow_right, size: 28, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSupportInfo(BuildContext context) {
    final String name;
    final String description;
    final bool isVerified;
    final String? avatar;

    if (widget.bot != null) {
      name = widget.bot!.name;
      description = 'Бот · ${_formatUsersCount(widget.bot!.usersCount)}';
      isVerified = widget.bot!.isVerified;
      avatar = widget.bot!.avatar;
    } else if (widget.infoApp != null) {
      name = widget.infoApp!.name;
      description = widget.infoApp!.description;
      isVerified = true;
      avatar = null;
    } else {
      name = S.of(context).chatifySupport;
      description = widget.support!.description;
      isVerified = true;
      avatar = null;
    }

    return Material(
      color: ChatifyColors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        mouseCursor: SystemMouseCursors.basic,
        borderRadius: BorderRadius.circular(8),
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: () {
          if (widget.infoApp != null) {
            final infoApp = widget.infoApp!;

            Navigator.push(context, createPageRoute(InfoAppInfoScreen(infoApp: infoApp)));

            return;
          }

          if (widget.bot != null) {
            final bot = widget.bot!;

            Navigator.push(context, createPageRoute(BotInfoScreen(bot: bot, user: widget.user)));

            return;
          }

          final support = widget.support;

          if (support == null) {
            return;
          }

          Navigator.push(context, createPageRoute(SupportInfoScreen(support: support)));
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                backgroundColor: ChatifyColors.blue,
                foregroundColor: ChatifyColors.black.withValues(alpha: 0.15),
                backgroundImage: avatar != null && avatar.isNotEmpty ? NetworkImage(avatar) : null,
                child: avatar == null || avatar.isEmpty
                  ? SvgPicture.asset(ChatifyVectors.masterBot, width: 33, height: 33, colorFilter: ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn))
                  : null,
              ),
              SizedBox(width: Platform.isWindows ? 14 : 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.zero,
                    child: Row(
                      children: [
                        Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: Platform.isWindows ? ChatifySizes.fontSizeSm : ChatifySizes.fontSizeMd, fontWeight: Platform.isWindows ? FontWeight.w600 : FontWeight.w400, height: 1.3),
                        ),
                        if (isVerified) ...[
                          SizedBox(width: 4),
                          SvgPicture.asset(ChatifyVectors.starburstCheck, width: 14, height: 14, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 13, fontWeight: FontWeight.w400, height: 1.3),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMorePopupMenu(BuildContext context) {
    showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(MediaQuery.of(context).size.width - 255, kToolbarHeight + 25, 8, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      constraints: const BoxConstraints(minWidth: 255, maxWidth: 255),
      menuPadding: EdgeInsets.symmetric(vertical: 4),
      color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
      items: [
        PopupMenuItem<int>(
          value: 5,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Медиа, ссылки и докум.',
            onTap: () {
              Navigator.pop(context, 5);
            },
          ),
        ),
        PopupMenuItem<int>(
          value: 6,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Очистить чат',
            onTap: () {
              Navigator.pop(context, 6);
            },
          ),
        ),
        PopupMenuItem<int>(
          value: 7,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Экспорт чата',
            onTap: () {
              Navigator.pop(context, 7);
            },
          ),
        ),
        PopupMenuItem<int>(
          value: 8,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Добавить иконку на экран',
            onTap: () {
              Navigator.pop(context, 8);
            },
          ),
        ),
      ],
    ).then((value) {
      if (value == null) return;
    });
  }
}
