import 'package:chatify/api/channel_api.dart';
import 'package:chatify/api/chat_api.dart';
import 'package:chatify/common/widgets/messages/info_message.dart';
import 'package:chatify/features/calls/widgets/popups/items/app_popup_menu_item.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/channel/screens/channel_info_screen.dart';
import 'package:chatify/features/channel/screens/channel_link_screen.dart';
import 'package:chatify/features/channel/widgets/bars/app_bars/channel_app_bar.dart';
import 'package:chatify/features/channel/widgets/cards/channel_message_card.dart';
import 'package:chatify/features/channel/widgets/cards/channel_welcome_card.dart';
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
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ChannelScreen extends StatefulWidget {
  final ChannelModel channel;

  const ChannelScreen({
    super.key,
    required this.channel,
  });

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  late final Stream<List<MessageModel>> _messagesStream;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _isAtChatTop = false;
  String? _floatingDate;

  @override
  void initState() {
    super.initState();
    _messagesStream = ChannelApi.getChannelMessages(widget.channel.id);
    _scrollController.addListener(_onScroll);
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

  Future<void> _sendMessage(String text) async {
    await ChannelApi.sendChannelMessage(channelId: widget.channel.id, text: text);
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      appBar: ChannelAppBar(
        channel: widget.channel,
        isPublic: true,
        onTitlePressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ChannelInfoScreen(channel: widget.channel)));
        },
        onLinkPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ChannelLinkScreen(channel: widget.channel)));
        },
        onMorePressed: () {
          PopupMenuButton<int>(
            tooltip: S.of(context).more,
            position: PopupMenuPosition.under,
            offset: const Offset(-8, 0),
            menuPadding: EdgeInsets.symmetric(vertical: 4),
            constraints: const BoxConstraints(minWidth: 0, maxWidth: 235),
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
              PopupMenuItem<int>(
                value: 1,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Информация о канале',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, createPageRoute(ChannelInfoScreen(channel: widget.channel)));
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 2,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: S.of(context).search,
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 3,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: S.of(context).share,
                  onTap: () async {
                    Navigator.pop(context);

                    final text = 'Подписывайтесь на ${widget.channel.name} канал в Chatify: ''https://chatify.ru/p.ru/channel/${widget.channel.id}';

                    await SharePlus.instance.share(ShareParams(text: text, title: widget.channel.name));
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 4,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Пригласить админов',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 5,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Добавить ярлык',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              PopupMenuItem<int>(
                value: 6,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AppPopupMenuItem(
                  text: 'Настройки канала',
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          );
        },
      ),
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: Stack(
            children: [
              Consumer<WallpaperProvider>(
                builder: (context, wallpaperProvider, child) {
                  final wallpaperKey = ChatApi.getConversationId(widget.channel.id);
                  final defaultImage = context.isDarkMode ? ChatifyImages.chatBackgroundDark : ChatifyImages.chatBackgroundLight;
                  final backgroundImage = wallpaperProvider.getBackgroundImage(wallpaperKey, defaultImage: defaultImage);

                  return Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage(backgroundImage), fit: BoxFit.cover)));
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    InfoMessage(
                      icon: SvgPicture.asset(ChatifyVectors.signal, width: 20, height: 20, colorFilter: ColorFilter.mode(ChatifyColors.primary, BlendMode.srcIn)),
                      title: 'Этот канал является общедоступным и виден всем, включая Chatify. Обеспечена дополнительная конфиденциальность вашего профиля и номера телефона. Нажмите, чтобы узнать больше.',
                      onTap: () {},
                    ),
                    SizedBox(height: 12),
                    InfoMessage(
                      title: 'Вы создали этот канал \'${widget.channel.name}\'',
                      onTap: () {},
                    ),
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
                        );
                      },
                    ),
                    Expanded(
                      child: StreamBuilder<List<MessageModel>>(
                        stream: _messagesStream,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Center(child: Text('Не удалось загрузить публикации'));
                          }

                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Center(
                              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
                            );
                          }

                          final messages = snapshot.data ?? [];

                          if (messages.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          if (messages.isEmpty) {
                            return Container(
                              key: const ValueKey('channel-message-viewport'),
                              child: ListView.builder(
                                controller: _scrollController,
                                reverse: true,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                itemCount: messages.length,
                                itemBuilder: (context, index) {
                                  final message = messages[index];

                                  return ChannelMessageCard(message: message);
                                },
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message = messages[index];

                              return ChannelMessageCard(message: message);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Padding(
                  padding: EdgeInsets.only(bottom: isKeyboardVisible ? 0 : MediaQuery.of(context).viewPadding.bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ChannelChatInput(focusNode: _focusNode, onSendMessage: _sendMessage),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: StreamBuilder<List<MessageModel>>(
                  stream: ChannelApi.getChannelMessages(widget.channel.id),
                  builder: (context, snapshot) {
                    final messages = snapshot.data ?? [];

                    if (messages.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return _buildDateSeparator(context, messages.last);
                  },
                ),
              ),
              Positioned(
                top: 3,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    offset: _isAtChatTop ? const Offset(0, -1.5) : Offset.zero,
                    child: AnimatedOpacity(duration: const Duration(milliseconds: 200), curve: Curves.easeInOut, opacity: _isAtChatTop ? 0 : 1, child: _buildBadge()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge() {
    if (_floatingDate == null || _floatingDate!.isEmpty || _isAtChatTop) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: Container(
            key: ValueKey(_floatingDate),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.softGrey,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
            ),
            child: Text(
              _floatingDate!,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
            ),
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
