import 'dart:developer';

import 'package:chatify/api/channel_api.dart';
import 'package:chatify/api/chat_api.dart';
import 'package:chatify/common/widgets/animations/scale_on_tap.dart';
import 'package:chatify/common/widgets/messages/info_message.dart';
import 'package:chatify/core/enums/snack_bar_position_type.dart';
import 'package:chatify/domain/targets/channel_chat_target.dart';
import 'package:chatify/features/calls/widgets/popups/items/app_popup_menu_item.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/channel/screens/channel_info_screen.dart';
import 'package:chatify/features/channel/screens/channel_link_screen.dart';
import 'package:chatify/features/channel/widgets/bars/app_bars/channel_app_bar.dart';
import 'package:chatify/features/channel/widgets/cards/channel_message_card.dart';
import 'package:chatify/features/channel/widgets/cards/channel_welcome_card.dart';
import 'package:chatify/features/channel/widgets/dialogs/create_channel_bottom_sheet_dialog.dart';
import 'package:chatify/features/channel/widgets/dialogs/items/channel_info_item.dart';
import 'package:chatify/features/channel/widgets/inputs/channel_chat_input.dart';
import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/generated/l10n/l10n.dart';
import 'package:chatify/provider/wallpaper_provider.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_images.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:chatify/utils/helper/date_util.dart';
import 'package:chatify/utils/popups/dialogs.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ChannelScreen extends StatefulWidget {
  final ChannelModel channel;
  final UserModel user;

  const ChannelScreen({
    super.key,
    required this.channel,
    required this.user,
  });

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  late final Stream<List<MessageModel>> _messagesStream;
  late final Stream<List<UserModel>> _adminsStream;
  final GlobalKey _moreButtonKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _isAtChatTop = false;
  bool _isSubscribing = false;
  bool _isSubscribed = false;
  String? _floatingDate;

  bool _isChannelAdmin(List<UserModel> admins) {
    return admins.any((admin) => admin.id == widget.user.id);
  }

  bool _isChannelCreator() {
    return widget.channel.ownerId == widget.user.id;
  }

  @override
  void initState() {
    super.initState();
    _messagesStream = ChannelApi.getChannelMessages(widget.channel.id);
    _adminsStream = ChannelApi.getChannelAdmins(widget.channel.id);
    _scrollController.addListener(_onScroll);
    _checkSubscription();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _floatingDate ??= DateUtil.getCallDateTime(context: context, time: widget.channel.createdAt.toDate(), showTime: false);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final isAtTop = _scrollController.offset <= 8;

    if (_isAtChatTop != isAtTop) {
      setState(() {
        _isAtChatTop = isAtTop;
      });
    }
  }

  void _forwardMessage(MessageModel message) {}

  Future<void> _checkSubscription() async {
    try {
      final followerDoc = await ChannelApi.channels.doc(widget.channel.id).collection('followers').doc(widget.user.id).get();

      if (!mounted) return;

      setState(() {
        _isSubscribed = followerDoc.exists;
      });
    } catch (e) {
      log('Ошибка проверки подписки: $e');
    }
  }

  Future<void> _sendMessage(String text) async {
    await ChannelApi.sendChannelMessage(channelId: widget.channel.id, text: text);
  }

  Future<void> _handleSubscribe() async {
    if (_isSubscribing || _isSubscribed) return;

    setState(() {
      _isSubscribing = true;
    });

    try {
      final subscribed = await ChannelApi.subscribeToChannel(widget.channel.id);

      if (!mounted) return;

      if (!subscribed) {
        setState(() {
          _isSubscribing = false;
          _isSubscribed = true;
        });
        return;
      }

      if (!mounted) return;

      setState(() {
        _isSubscribing = false;
        _isSubscribed = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSubscribing = false;
      });

      CustomIconSnackBar.showAnimatedSnackBar(
        context,
        'Не удалось подписаться на канал',
        icon: SvgPicture.asset(ChatifyVectors.closeCircle, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.danger, BlendMode.srcIn)),
        iconColor: ChatifyColors.danger,
        position: SnackBarPositionType.bottom,
        offset: 20,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ChannelAppBar(
        channel: widget.channel,
        moreButtonKey: _moreButtonKey,
        isPublic: true,
        onTitlePressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ChannelInfoScreen(channel: widget.channel)));
        },
        onLinkPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ChannelLinkScreen(channel: widget.channel)));
        },
        onMorePressed: () async {
          final buttonContext = _moreButtonKey.currentContext;
          if (buttonContext == null) return;

          final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
          final button = buttonContext.findRenderObject() as RenderBox;
          final buttonOffset = button.localToGlobal(Offset.zero, ancestor: overlay);
          final buttonRect = Rect.fromLTWH(buttonOffset.dx, buttonOffset.dy, button.size.width, button.size.height);
          final position = RelativeRect.fromRect(Rect.fromLTWH(buttonRect.left, buttonRect.bottom - 6, buttonRect.width, 0), Offset.zero & overlay.size);

          final selected = await showMenu<int>(
            context: context,
            position: position,
            color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            menuPadding: EdgeInsets.symmetric(vertical: 4),
            constraints: const BoxConstraints(minWidth: 0, maxWidth: 235),
            items: [
              PopupMenuItem(
                value: 1,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(text: 'Информация о канале', onTap: () => Navigator.pop(context, 1)),
              ),
              PopupMenuItem(
                value: 2,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(text: S.of(context).search, onTap: () => Navigator.pop(context, 2)),
              ),
              PopupMenuItem(
                value: 3,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(text: S.of(context).share, onTap: () => Navigator.pop(context, 3)),
              ),
              PopupMenuItem(
                value: 4,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(text: 'Пригласить админов', onTap: () => Navigator.pop(context, 4)),
              ),
              PopupMenuItem(
                value: 5,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(text: 'Добавить ярлык', onTap: () => Navigator.pop(context, 5)),
              ),
              PopupMenuItem(
                value: 6,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(text: 'Настройки канала', onTap: () => Navigator.pop(context, 6)),
              ),
            ],
          );

          switch (selected) {
            case 1:
              Navigator.push(context, createPageRoute(ChannelInfoScreen(channel: widget.channel)));
              break;
            case 2:
              break;
            case 3:
              final text = 'Подписывайтесь на ${widget.channel.name} канал в Chatify: ''https://chatify.ru/p.ru/channel/${widget.channel.id}';
              await SharePlus.instance.share(ShareParams(text: text, title: widget.channel.name));
              break;
            case 4:
              break;
            case 5:
              break;
            case 6:
              break;
          }
        },
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Consumer<WallpaperProvider>(
                builder: (context, wallpaperProvider, child) {
                  final wallpaperKey = ChatApi.getConversationId(widget.channel.id);
                  final defaultImage = context.isDarkMode ? ChatifyImages.chatBackgroundDark : ChatifyImages.chatBackgroundLight;
                  final backgroundImage = wallpaperProvider.getBackgroundImage(wallpaperKey, defaultImage: defaultImage);

                  return Image.asset(backgroundImage, fit: BoxFit.cover);
                },
              ),
            ),
            Column(
              children: [
                Expanded(
                  child: ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const ClampingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                                  child: _buildBadge(),
                                ),
                                InfoMessage(
                                  icon: SvgPicture.asset(ChatifyVectors.signal, width: 20, height: 20, colorFilter: ColorFilter.mode(ChatifyColors.primary, BlendMode.srcIn)),
                                  title: 'Этот канал является общедоступным и виден всем, включая Chatify. Обеспечена дополнительная конфиденциальность вашего профиля и номера телефона. Нажмите, чтобы узнать больше.',
                                  onTap: () {},
                                ),
                                const SizedBox(height: 12),
                                InfoMessage(title: 'Вы создали этот канал \'${widget.channel.name}\'', onTap: () {}),
                                const SizedBox(height: 16),
                                StreamBuilder<List<UserModel>>(
                                  stream: ChannelApi.getChannelAdmins(widget.channel.id),
                                  builder: (context, snapshot) {
                                    final admins = snapshot.data ?? [];

                                    return ChannelWelcomeCard(
                                      channel: widget.channel,
                                      hasAdmins: admins.isNotEmpty,
                                      onEditImage: () {},
                                      onShowMore: () {},
                                      onShareLink: () {},
                                      onShareStatus: () {},
                                      onInviteAdmin: () {
                                        showCreateChannelBottomSheet(
                                          context,
                                          widget.user,
                                          titleText: 'Пригласить админов',
                                          buttonText: 'Пригласить',
                                          showHeaderImage: false,
                                          showLearnMore: true,
                                          showCloseButton: true,
                                          maxHeightFactor: 0.67,
                                          infoItems: [
                                            const ChannelInfoItem(
                                              icon: Icons.edit_outlined,
                                              title: 'Администраторы могут отправлять обновления',
                                              description: 'Администраторы также могут изменять профиль и настройки канала.',
                                            ),
                                            const ChannelInfoItem(
                                              icon: Icons.remove_red_eye_outlined,
                                              title: 'Вы видны другим администраторам',
                                              description: 'Администраторы этого канала могут видеть ваш номер телефона, фотографию профиля, имя или имя пользователя, но подписчики — нет.',
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),
                        StreamBuilder<List<MessageModel>>(
                          stream: _messagesStream,
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(16), child: Center(child: Text('Не удалось загрузить публикации'))));
                            }

                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(25),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)),
                                      strokeWidth: 3,
                                    ),
                                  ),
                                ),
                              );
                            }

                            final messages = snapshot.data ?? [];

                            if (messages.isEmpty) {
                              return const SliverToBoxAdapter(child: SizedBox.shrink());
                            }

                            return SliverList(
                              delegate: SliverChildBuilderDelegate((context, index) {
                                final message = messages[index];
                                final messageDate = message.sent.toDate();
                                final isFirstMessageOfDay = index == 0 || !DateUtils.isSameDay(messageDate, messages[index - 1].sent.toDate());

                                return Column(
                                  children: [
                                    if (isFirstMessageOfDay)
                                      _buildDateSeparator(context, message, isOldestDateSeparator: index == 0),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      child: ChannelMessageCard(
                                        message: message,
                                        viewsCount: 0,
                                        onForward: (message) {
                                          _forwardMessage(message);
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                              childCount: messages.length,
                            ));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                _buildAnimatedBottomPanel(),
              ],
            ),
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: StreamBuilder<List<MessageModel>>(
                stream: _messagesStream,
                builder: (context, snapshot) {
                  final messages = snapshot.data ?? [];

                  if (messages.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return _buildDateSeparator(context, messages.last);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscribePanel() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: ScaleOnTap(
              scaleFactor: 0.99,
              onTap: _handleSubscribe,
              child: ElevatedButton(  onPressed: _isSubscribing || _isSubscribed ? null : _handleSubscribe,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                  foregroundColor: ChatifyColors.black.withValues(alpha: 0.2),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  side: BorderSide.none,
                ),
                child: _isSubscribing
                  ? const SizedBox(key: ValueKey('loading'), width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2.2, color: ChatifyColors.white))
                  : _isSubscribed
                    ? const Icon(Icons.check_circle, key: ValueKey('success'), size: 23, color: ChatifyColors.white)
                    : Text('Подписаться на канал', key: const ValueKey('subscribe'), style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, height: 1.4),
              children: [
                const TextSpan(text: 'На этом канале добавлена функция обеспечения конфиденциальности вашего профиля и номера телефона. '),
                TextSpan(
                  text: 'Подробнее',
                  style: TextStyle(color: ChatifyColors.lightBlueLink, fontWeight: FontWeight.w500),
                  recognizer: TapGestureRecognizer()..onTap = () {},
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(color: ChatifyColors.nightGrey, border: Border(top: BorderSide(color: ChatifyColors.youngNight, width: 1))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Включите звук, чтобы получать уведомления для этого канала.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ScaleOnTap(
                  scaleFactor: 0.99,
                  onTap: () {},
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ChatifyColors.darkerGrey,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                      side: BorderSide(color: ChatifyColors.darkGrey.withValues(alpha: 0.4), width: 0.8),
                    ),
                    child: Text(
                      'Не сейчас',
                      style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ScaleOnTap(
                  scaleFactor: 0.99,
                  onTap: () {},
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                      foregroundColor: ChatifyColors.black.withValues(alpha: 0.2),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                      side: BorderSide.none,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined, size: 19, color: ChatifyColors.black),
                        SizedBox(width: 7),
                        Text('Приглушенный', style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                      ],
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

  Widget _buildAnimatedBottomPanel() {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        reverseDuration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final isNotificationPanel = child.key == const ValueKey('notification_panel');

          return SlideTransition(
            position: Tween<Offset>(begin: Offset(0, isNotificationPanel ? 1 : -0.15), end: Offset.zero).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: _isSubscribed
          ? KeyedSubtree(key: const ValueKey('notification_panel'), child: _buildNotificationPanel())
          : KeyedSubtree(key: const ValueKey('subscribe_panel'), child: _buildBottomPanel(),
        ),
      ),
    );
  }

  Widget _buildBottomPanel() {
    if (_isChannelCreator()) {
      return _buildChatInput();
    }

    return StreamBuilder<List<UserModel>>(
      stream: _adminsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(height: 60, child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3)));
        }

        final admins = snapshot.data ?? [];

        if (_isChannelAdmin(admins)) {
          return _buildChatInput();
        }

        return _buildSubscribePanel();
      },
    );
  }

  Widget _buildChatInput() {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : MediaQuery.of(context).viewPadding.bottom),
      child: ChannelChatInput(
        focusNode: _focusNode,
        onSendMessage: _sendMessage,
        chatTarget: ChannelChatTarget(widget.channel),
        channel: widget.channel,
      ),
    );
  }

  Widget _buildBadge() {
    final date = DateUtil.getCallDateTime(context: context, time: widget.channel.createdAt.toDate(), showTime: false);

    return IgnorePointer(
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.softGrey,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: Text(
            date,
            style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSeparator(BuildContext context, MessageModel message, {bool isOldestDateSeparator = false}) {
    final date = message.sent.toDate();

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        margin: EdgeInsets.only(top: isOldestDateSeparator && _isAtChatTop ? 3 : 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.softGrey,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
        ),
        child: Text(
          DateUtil.getCallDateTime(context: context, time: date, showTime: false),
          style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
        ),
      ),
    );
  }
}
