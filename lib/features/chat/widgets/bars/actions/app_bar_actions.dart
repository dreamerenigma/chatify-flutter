import 'dart:io';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/popups/custom_tooltip.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import 'package:heroicons/heroicons.dart';
import '../../../../../common/widgets/buttons/custom_search_button.dart';
import '../../../../../core/enums/tooltip_position_type.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_vectors.dart';
import '../../../../../utils/devices/device_utility.dart';
import '../../../../../utils/platforms/platform_utils.dart';
import '../../../../calls/widgets/popups/items/app_popup_menu_item.dart';
import '../../../../group/widgets/buttons/call_options_popup_button.dart';
import '../../../../utils/dialogs/no_internet_connection_dialog.dart';
import '../../../models/user_model.dart';
import '../../dialogs/chat_info_dialog.dart';

class AppBarActions extends StatefulWidget {
  final UserModel user;
  final VoidCallback? onVideoCall;
  final VoidCallback? onAudioCall;
  final VoidCallback? onSearch;
  final bool showAudioCall;
  final bool showVideoCallMenu;
  final bool isGroup;
  final void Function(int)? onPopupItemSelected;

  const AppBarActions({
    super.key,
    required this.user,
    this.onVideoCall,
    this.onAudioCall,
    this.onSearch,
    this.showAudioCall = true,
    this.showVideoCallMenu = false,
    this.isGroup = false,
    this.onPopupItemSelected,
  });

  @override
  State<AppBarActions> createState() => _AppBarActionsState();
}

class _AppBarActionsState extends State<AppBarActions> with SingleTickerProviderStateMixin {
  final GlobalKey _chatOptionsIconKey = GlobalKey();
  late AnimationController _searchController;
  late Animation<double> _searchScaleAnimation;

  bool get isMobile => Platform.isIOS || Platform.isAndroid;
  bool get isCurrentUser => widget.user.id == FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _searchController = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
    _searchScaleAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(CurvedAnimation(parent: _searchController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (Platform.isWindows && !isCurrentUser) ...[
          Container(
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.isDarkMode ? ChatifyColors.mildNight.withAlpha((0.5 * 255).toInt()) : ChatifyColors.grey, width: 1),
              color: context.isDarkMode ? ChatifyColors.mildNight.withAlpha((0.5 * 255).toInt()) : ChatifyColors.transparent,
            ),
            child: Row(
              children: [
                _buildVideoCallButton(context),
                if (widget.showAudioCall) ...[
                  if (!isMobile) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: VerticalDivider(color: context.isDarkMode ? ChatifyColors.mildNight.withAlpha((0.5 * 255).toInt()) : ChatifyColors.grey, thickness: 1, width: 1),
                    ),
                  ],
                  _buildIcon(
                    context,
                    message: S.of(context).audioCall,
                    icon: SvgPicture.asset(ChatifyVectors.calls, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, BlendMode.srcIn), width: 22, height: 22),
                    onTap: () async {
                      if (await DeviceUtils.hasInternetConnection()) {
                        widget.onAudioCall?.call();
                      } else {
                        showNoInternetConnectionDialog(context);
                      }
                    },
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (widget.isGroup) ...[
          SizedBox(height: 44, child: Center(child: _buildVideoCallButton(context))),
        ] else if (!isCurrentUser) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: InkWell(
                  onTap: widget.onVideoCall,
                  mouseCursor: SystemMouseCursors.basic,
                  borderRadius: BorderRadius.circular(30),
                  splashColor: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.steelGrey,
                  highlightColor: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.steelGrey,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: HeroIcon(HeroIcons.videoCamera, size: 26, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black),
                  ),
                ),
              ),
              if (!widget.isGroup) ...[
                SizedBox(width: 4),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: InkWell(
                    onTap: widget.onAudioCall,
                    mouseCursor: SystemMouseCursors.basic,
                    borderRadius: BorderRadius.circular(30),
                    splashColor: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.steelGrey,
                    highlightColor: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.steelGrey,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: SvgPicture.asset(ChatifyVectors.calls, width: 24, height: 24, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, BlendMode.srcIn)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
        if (Platform.isWindows)
          const SizedBox(width: 5),
        if (Platform.isWindows)
          CustomSearchButton(
            searchController: _searchController,
            searchScaleAnimation: _searchScaleAnimation,
            onPressed: widget.onSearch,
            padding: EdgeInsets.zero,
          ),
        CustomTooltip(
          message: S.of(context).more,
          verticalOffset: -40,
          horizontalOffset: -20,
          position: TooltipPositionType.bottom,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Theme(
              data: Theme.of(context).copyWith(splashColor: ChatifyColors.darkerGrey, highlightColor: ChatifyColors.darkerGrey, hoverColor: ChatifyColors.darkerGrey),
              child: IconButton(
                key: _chatOptionsIconKey,
                padding: EdgeInsets.zero,
                icon: Icon(Icons.more_vert, size: 25, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black),
                onPressed: () {
                  if (Platform.isWindows) {
                    final RenderBox renderBox = _chatOptionsIconKey.currentContext!.findRenderObject() as RenderBox;
                    final iconPosition = renderBox.localToGlobal(Offset.zero);
                    final iconSize = renderBox.size;
                    final position = Offset(iconPosition.dx + iconSize.width - 240 - 30, iconPosition.dy + iconSize.height - 40);

                    showChatInfoDialog(context: context, position: position, user: widget.user);
                  } else {
                    _showPopupMenu(context);
                  }
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.lightGrey;
                    }
                    return ChatifyColors.transparent;
                  }),
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(isWindows ? 6 : 40))),
                  overlayColor: WidgetStateProperty.all(ChatifyColors.darkGrey.withAlpha((0.1 * 255).toInt())),
                ),
                color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<int> _popupItem(BuildContext context, int value, String title) {
    return PopupMenuItem<int>(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: AppPopupMenuItem(
        text: title,
        onTap: () {
          Navigator.pop(context, value);
        },
      ),
    );
  }

  Widget _buildIcon(
    BuildContext context, {
    required String message,
    required Widget icon,
    required VoidCallback? onTap,
    required BorderRadius borderRadius,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  }) {
    return CustomTooltip(
      message: message,
      verticalOffset: -40,
      horizontalOffset: -50,
      position: TooltipPositionType.bottom,
      child: InkWell(
        onTap: onTap,
        mouseCursor: SystemMouseCursors.basic,
        splashColor: ChatifyColors.transparent,
        highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.3 * 255).toInt()) : ChatifyColors.steelGrey,
        borderRadius: borderRadius,
        child: Container(padding: padding, child: icon),
      ),
    );
  }

  void _showPopupMenu(BuildContext context) {
    final isCurrentUser = widget.user.id == FirebaseAuth.instance.currentUser?.uid;

    showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(MediaQuery.of(context).size.width - 235, kToolbarHeight + 25, 8, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      constraints: const BoxConstraints(minWidth: 235, maxWidth: 235),
      menuPadding: EdgeInsets.symmetric(vertical: 4),
      color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
      items: [
        if (widget.isGroup) ...[
          _popupItem(context, 1, S.of(context).addParticipants),
          PopupMenuDivider(height: 8, indent: 0, endIndent: 0, color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.buttonDisabled),
          _popupItem(context, 2, S.of(context).groupData),
          _popupItem(context, 3, S.of(context).mediaGroups),
        ] else if (!isCurrentUser) ...[
          _popupItem(context, 4, S.of(context).newGroup),
          PopupMenuDivider(height: 8, indent: 0, endIndent: 0, color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.buttonDisabled),
          _popupItem(context, 5, 'Перевести деньги'),
          _popupItem(context, 6, 'Просмотр контакта'),
        ],
        if (!widget.isGroup && isCurrentUser)
          _popupItem(context, 7, 'Добавить контакт'),
        _popupItem(context, 8, S.of(context).search),
        if (!widget.isGroup)
          _popupItem(context, 9, 'Медиа, ссылки и докум.'),
        if (widget.isGroup || !isCurrentUser)
          _popupItem(context, 10, S.of(context).noSound),
        _popupItem(context, 11, S.of(context).disappearingMessages),
        _popupItem(context, 12, 'Тема чата'),
        if (widget.isGroup || !isCurrentUser)
          PopupMenuDivider(height: 8, indent: 0, endIndent: 0, color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.buttonDisabled),
        PopupMenuItem<int>(
          value: 13,
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: ChatifyColors.transparent,
              child: InkWell(
                splashFactory: NoSplash.splashFactory,
                borderRadius: BorderRadius.circular(ChatifySizes.inputFieldRadius),
                splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                onTap: () {
                  Navigator.pop(context, 13);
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
    ).then((value) {
      if (value == null) return;

      if (value == 13) {
        _showMorePopupMenu(context);
        return;
      }

      widget.onPopupItemSelected?.call(value);
    });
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
          value: 14,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Пожаловаться',
            onTap: () => Navigator.pop(context, 14),
          ),
        ),
        PopupMenuItem<int>(
          value: 15,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Заблокировать',
            onTap: () => Navigator.pop(context, 15),
          ),
        ),
        PopupMenuItem<int>(
          value: 16,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Очистить чат',
            onTap: () => Navigator.pop(context, 16),
          ),
        ),
        PopupMenuItem<int>(
          value: 17,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Экспорт чата',
            onTap: () => Navigator.pop(context, 17),
          ),
        ),
        PopupMenuItem<int>(
          value: 18,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Добавить иконку на экран',
            onTap: () => Navigator.pop(context, 18),
          ),
        ),
        PopupMenuItem<int>(
          value: 19,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: AppPopupMenuItem(
            text: 'Добавить в список',
            onTap: () => Navigator.pop(context, 19),
          ),
        ),
      ],
    ).then((value) {
      if (value == null) return;

      widget.onPopupItemSelected?.call(value);
    });
  }

  Widget _buildVideoCallButton(BuildContext context) {
    if (!widget.showVideoCallMenu) {
      return _buildIcon(
        context,
        message: S.of(context).videoCall,
        icon: SvgPicture.asset(ChatifyVectors.videoCameraOutline, width: 26, height: 26, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
        onTap: () async {
          if (await DeviceUtils.hasInternetConnection()) {
            widget.onVideoCall?.call();
          } else {
            showNoInternetConnectionDialog(context);
          }
        },
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
      );
    }

    return CallOptionsPopupButton(
      onSelected: (value) async {
        switch (value) {
          case 1:
            if (await DeviceUtils.hasInternetConnection()) {
              widget.onAudioCall?.call();
            } else {
              showNoInternetConnectionDialog(context);
            }
            break;
          case 2:
            if (await DeviceUtils.hasInternetConnection()) {
              widget.onVideoCall?.call();
            } else {
              showNoInternetConnectionDialog(context);
            }
            break;
          case 3:
          case 4:
          case 5:
            widget.onPopupItemSelected?.call(value);
            break;
        }
      },
    );
  }
}

