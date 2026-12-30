import 'dart:developer';
import 'package:chatify/api/apis.dart';
import 'package:chatify/common/widgets/switches/custom_switch.dart';
import 'package:chatify/features/calls/widgets/popups/items/app_popup_menu_item.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/channel/screens/channel_alerts_screen.dart';
import 'package:chatify/features/channel/screens/channel_image_viewer_screen.dart';
import 'package:chatify/features/channel/screens/channel_settings_screen.dart';
import 'package:chatify/features/channel/widgets/dialogs/create_channel_bottom_sheet_dialog.dart';
import 'package:chatify/features/channel/widgets/images/placeholder_channel_image.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:chatify/features/group/widgets/images/placeholder_group_image.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/personalization/widgets/items/profile_settings_item.dart';
import 'package:chatify/features/updates/widgets/options/action_option.dart';
import 'package:chatify/features/utils/widgets/dialogs/edit_image_bottom_dialog.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/generated/l10n/l10n.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class ChannelInfoScreen extends StatefulWidget {
  final ChannelModel channel;

  const ChannelInfoScreen({
    super.key,
    required this.channel,
  });

  @override
  State<ChannelInfoScreen> createState() => _ChannelInfoScreenState();
}

class _ChannelInfoScreenState extends State<ChannelInfoScreen> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _channelStream;
  late final Stream<List<UserModel>> _ownerStream;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _channelAvatarKey = GlobalKey();
  final GlobalKey _headerKey = GlobalKey();
  final ValueNotifier<double> _headerProgress = ValueNotifier(0);
  bool _translateEnabled = false;
  bool _isSavingTranslation = false;

  String _getSubscribersText(int count) {
    final lastTwoDigits = count % 100;
    final lastDigit = count % 10;

    String word;

    if (lastTwoDigits >= 11 && lastTwoDigits <= 14) {
      word = 'подписчиков';
    } else if (lastDigit == 1) {
      word = 'подписчик';
    } else if (lastDigit >= 2 && lastDigit <= 4) {
      word = 'подписчика';
    } else {
      word = 'подписчиков';
    }

    return '$count $word';
  }

  String _formatCreationDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$day.$month.$year';
  }

  Stream<List<UserModel>> _getChannelOwner() {
    return APIs.getAllUsers([widget.channel.ownerId]).map((snapshot) => snapshot.docs.map((doc) => APIs.createChatUserFromData(doc.data())).toList());
  }

  @override
  void initState() {
    super.initState();
    _ownerStream = _getChannelOwner();
    _channelStream = FirebaseFirestore.instance.collection('Channels').doc(widget.channel.id).snapshots();
    _scrollController.addListener(_updateHeaderProgress);
    _loadTranslationSetting();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateHeaderProgress);
    _scrollController.dispose();
    _headerProgress.dispose();
    super.dispose();
  }

  void _updateHeaderProgress() {
    final avatarContext = _channelAvatarKey.currentContext;
    final headerContext = _headerKey.currentContext;

    if (avatarContext == null || headerContext == null) return;

    final avatarBox = avatarContext.findRenderObject() as RenderBox?;
    final headerBox = headerContext.findRenderObject() as RenderBox?;

    if (avatarBox == null || headerBox == null) return;

    final avatarCenter = avatarBox.localToGlobal(Offset(0, avatarBox.size.height / 2)).dy;
    final headerCenter = headerBox.localToGlobal(Offset(0, headerBox.size.height / 2)).dy;
    final progress = ((headerCenter + 25 - avatarCenter) / 50).clamp(0.0, 1.0);

    if (_headerProgress.value != progress) {
      _headerProgress.value = progress;
    }
  }

  Future<void> _loadTranslationSetting() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('Channels').doc(widget.channel.id).get();

      if (!mounted) return;

      setState(() {
        _translateEnabled = doc.data()?['translateEnabled'] as bool? ?? false;
      });
    } catch (e) {
      log('Failed to load translation setting: $e');
    }
  }

  Future<void> _onTranslateChanged(bool value) async {
    if (_isSavingTranslation) return;

    final previousValue = _translateEnabled;

    setState(() {
      _translateEnabled = value;
      _isSavingTranslation = true;
    });

    try {
      await FirebaseFirestore.instance.collection('Channels').doc(widget.channel.id).update({'translateEnabled': value});
    } catch (e) {
      log('Failed to update translation setting: $e');

      if (mounted) {
        setState(() {
          _translateEnabled = previousValue;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSavingTranslation = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: MediaQuery.of(context).size.width, height: MediaQuery.of(context).size.height * .03 + 56),
                Expanded(
                  child: ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: ScrollbarTheme(
                      data: ScrollbarThemeData(thumbColor: WidgetStateProperty.all(ChatifyColors.darkerGrey)),
                      child: Scrollbar(
                        thickness: 4,
                        thumbVisibility: false,
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                                stream: _channelStream,
                                builder: (context, snapshot) {
                                  final subscribersCount = snapshot.data?.data()?['subscribersCount'] as int? ?? widget.channel.subscribersCount;

                                  return _buildChannelInfo(context, widget.channel, subscribersCount);
                                },
                              ),
                              _buildChannelSettings(),
                              CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 20),
                              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                                stream: _channelStream,
                                builder: (context, snapshot) {
                                  final subscribersCount = snapshot.data?.data()?['subscribersCount'] as int? ?? widget.channel.subscribersCount;

                                  return _buildChannelManagement(widget.channel, subscribersCount);
                                },
                              ),
                              StreamBuilder<List<UserModel>>(
                                stream: _ownerStream,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3)),
                                    );
                                  }

                                  if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  final owner = snapshot.data!.first;

                                  return _buildChannelMembers(owner: owner, admins: const []);
                                },
                              ),
                              SizedBox(height: 8),
                              _buildChannelAdditionalSettings(translateEnabled: _translateEnabled, onTranslateChanged: _onTranslateChanged),
                              SizedBox(height: 25),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            _buildAnimatedHeader(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedHeader() {
    return ValueListenableBuilder<double>(
      valueListenable: _headerProgress,
      builder: (context, progress, child) {
        final borderOpacity = ((progress - 0.9) / 0.1).clamp(0.0, 1.0);

        return Positioned(
          top: 25,
          left: 0,
          right: 0,
          child: Container(
            key: _headerKey,
            height: 60,
            decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.lightGrey),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: IconButton(
                    icon: Icon(Icons.arrow_back_rounded, size: 25, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Positioned(
                  left: 55,
                  right: 55,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: progress,
                      child: Transform.translate(
                        offset: Offset(0, 8 * (1 - progress)),
                        child: Row(
                          children: [
                            PlaceholderChannelImage(image: widget.channel.image, size: 42),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.channel.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 2),
                                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                                    stream: _channelStream,
                                    initialData: null,
                                    builder: (context, snapshot) {
                                      final subscribersCount = snapshot.data?.data()?['subscribersCount'] as int? ?? widget.channel.subscribersCount;

                                      return Text(
                                        'Канал · ${_getSubscribersText(subscribersCount)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                                      );
                                    },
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
                Positioned(
                  right: 2,
                  child: PopupMenuButton<int>(
                    tooltip: S.of(context).more,
                    position: PopupMenuPosition.under,
                    offset: const Offset(-8, 0),
                    menuPadding: const EdgeInsets.symmetric(vertical: 4),
                    constraints: const BoxConstraints(minWidth: 0, maxWidth: 290),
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
                      overlayColor: WidgetStateProperty.all(ChatifyColors.softNight.withAlpha(25)),
                    ),
                    color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 1,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AppPopupMenuItem(
                          text: 'Добавить подписчиков',
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                      PopupMenuItem(
                        value: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AppPopupMenuItem(
                          text: 'Изменить название',
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                      PopupMenuItem(
                        value: 3,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AppPopupMenuItem(
                          text: 'Редактировать описание',
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                      PopupMenuItem(
                        value: 4,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AppPopupMenuItem(
                          text: 'Создать похожий канал',
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Opacity(opacity: borderOpacity, child: Container(height: 1, color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.buttonDisabled)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChannelInfo(BuildContext context, ChannelModel channel, int subscribersCount) {
    List<Widget> channelInfoWidgets = [];

    channelInfoWidgets.add(SizedBox(height: MediaQuery.of(context).size.height * .01));
    channelInfoWidgets.add(
      GestureDetector(
        onTap: () async {
          final hasChannelImage = channel.image.isNotEmpty;

          if (hasChannelImage) {

            final imageUrl = await APIs.getMediaUrl(channel.image);

            if (!context.mounted) return;

            Navigator.push(context, createPageRoute(ChannelImageViewerScreen(image: imageUrl, channel: channel)));
          } else {
            showEditImageBottomDialog(
              context,
              title: 'Картинка канала',
              onDeletePressed: () {},
              onImageSelected: (value) {},
              onEmojiSelected: (Color color, String emoji) {},
            );
          }
        },
        child: Center(
          child: KeyedSubtree(
            key: _channelAvatarKey,
            child: PlaceholderChannelImage(image: channel.image, size: 120),
          ),
        ),
      ),
    );
    channelInfoWidgets.add(SizedBox(height: MediaQuery.of(context).size.height * .008));
    channelInfoWidgets.add(Padding(padding: const EdgeInsets.symmetric(horizontal: 50), child: Center(child: Text(channel.name, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400), maxLines: 2, textAlign: TextAlign.center))));
    channelInfoWidgets.add(SizedBox(height: MediaQuery.of(context).size.height * .004));
    channelInfoWidgets.add(
      Center(
        child: Text(
          'Канал · ${_getSubscribersText(subscribersCount)}',
          style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
        ),
      ),
    );
    channelInfoWidgets.add(SizedBox(height: MediaQuery.of(context).size.height * .025));
    channelInfoWidgets.add(
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ActionOption(
            width: 78,
            svgAsset: ChatifyVectors.arrowBendDoubleUpRight,
            iconColor: colorsController.getColor(colorsController.selectedColorScheme.value),
            label: 'Вперед',
            onTap: () {},
          ),
          SizedBox(width: MediaQuery.of(context).size.width * 0.03),
          ActionOption(
            width: 78,
            icon: Icons.share_outlined,
            iconColor: colorsController.getColor(colorsController.selectedColorScheme.value),
            label: S.of(context).share,
            onTap: () async {
              final text = 'Подписывайтесь на ${widget.channel.name} канал в Chatify: ''https://chatify.ru/p.ru/channel/${widget.channel.id}';

              await SharePlus.instance.share(ShareParams(text: text, title: widget.channel.name));
            },
          ),
          SizedBox(width: MediaQuery.of(context).size.width * 0.03),
          ActionOption(
            width: 78,
            icon: Icons.search,
            iconColor: colorsController.getColor(colorsController.selectedColorScheme.value),
            label: S.of(context).search,
            onTap: () {},
          ),
        ],
      ),
    );
    channelInfoWidgets.add(CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 15, bottom: 20));
    channelInfoWidgets.add(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (channel.description.trim().isNotEmpty) ...[
              Text(
                channel.description,
                style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4),
              ),
              const SizedBox(height: 12),
            ] else
              Text(
                S.of(context).addGroupDescription,
                style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w500),
              ),
            Text('Канал создан ${_formatCreationDate(channel.createdAt)}', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400)),
          ],
        ),
      ),
    );
    channelInfoWidgets.add(CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 15, bottom: 20));
    channelInfoWidgets.add(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Аналитика за последние 30 дней', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                SizedBox(width: 4),
                Icon(Icons.info_outline_rounded, size: 22, color: ChatifyColors.darkGrey),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildInsightCard(value: '_ _', title: 'Достигли счёта')),
                const SizedBox(width: 12),
                Expanded(child: _buildInsightCard(value: subscribersCount > 1 ? subscribersCount.toString() : '_ _', title: 'Подписчики')),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Аналитические данные становятся доступны после достижения 100 подписчиков.',
              style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
    channelInfoWidgets.add(SizedBox(height: MediaQuery.of(context).size.height * .025));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.lightGrey),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: channelInfoWidgets),
    );
  }

  Widget _buildInsightCard({required String value, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightGrey, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeBg, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }

  Widget _buildChannelSettings() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.lightGrey),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 10),
          ProfileSettingsItem(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            icon: Icon(Icons.notifications_none_rounded, size: 25, color: ChatifyColors.darkGrey),
            title: 'Уведомления',
            onTap: () {},
          ),
          const SizedBox(height: 5),
          ProfileSettingsItem(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            icon: Icon(Icons.public_rounded, size: 25, color: ChatifyColors.darkGrey),
            title: 'Публичный канал',
            subtitle: 'Все, чем вы делитесь, видно всем, кроме вашего номера телефона. Нажмите, чтобы узнать больше.',
            onTap: () {
              showCreateChannelBottomSheet(
                context,
                APIs.me,
                buttonText: 'OK',
                titleText: 'Об этом канале',
                showLearnMore: true,
                onLearnMore: () {},
              );
            },
          ),
          const SizedBox(height: 5),
          ProfileSettingsItem(
            icon: SvgPicture.asset(ChatifyVectors.settingsOutline, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn), width: 25, height: 25),
            title: 'Настройки канала',
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            onTap: () {
              Navigator.push(context, createPageRoute(ChannelSettingsScreen(channel: widget.channel)));
            },
          ),
          ProfileSettingsItem(
            icon: Icon(Icons.warning_amber_outlined, size: 25, color: ChatifyColors.darkGrey),
            title: 'Предупреждения канала',
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            onTap: () {
              Navigator.push(context, createPageRoute(ChannelAlertsScreen(channel: widget.channel)));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChannelManagement(ChannelModel channel, int subscribersCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 12),
          child: Row(
            children: [
              Text(
                '${_getSubscribersText(subscribersCount)}',
                style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w400),
              ),
              const Spacer(),
              Icon(Icons.search_rounded, size: 23, color: ChatifyColors.darkGrey),
            ],
          ),
        ),
        SizedBox(height: 4),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildChannelAction(icon: Icons.person_add_alt_1_rounded, title: 'Пригласить подписчиков', onTap: () {}),
            _buildChannelAction(icon: Icons.add_rounded, iconSize: 28, title: 'Пригласить админов', onTap: () {}),
            _buildChannelAction(icon: Icons.link_rounded, iconSize: 28, title: 'Ссылка на канал', onTap: () {}),
            const SizedBox(height: 3),
          ],
        ),
      ],
    );
  }

  Widget _buildChannelAction({required IconData icon, required String title, required VoidCallback onTap, double iconSize = 25}) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: colorsController.getColor(colorsController.selectedColorScheme.value), shape: BoxShape.circle),
                child: Icon(icon, size: iconSize, color: ChatifyColors.black),
              ),
              const SizedBox(width: 14),
              Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChannelMemberTile({required UserModel member, required bool isOwner}) {
    final isMe = member.id == APIs.me.id;

    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              PlaceholderGroupImage(image: member.image, size: 48, placeholderIcon: SvgPicture.asset(ChatifyVectors.profile, width: 48, height: 48)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isMe ? 'Вы' : member.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorsController.getColor(colorsController.selectedColorScheme.value).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isOwner ? 'Владелец' : 'Админ',
                            style: TextStyle(color: ChatifyColors.white.withValues(alpha: 0.4), fontSize: ChatifySizes.fontSizeXs, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Вы невидимы для подписчиков.",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChannelMembers({required UserModel owner, List<UserModel> admins = const []}) {
    return Column(
      children: [
        _buildChannelMemberTile(member: owner, isOwner: true),
        ...admins.map((admin) => _buildChannelMemberTile(member: admin, isOwner: false)),
      ],
    );
  }

  Widget _buildChannelAdditionalSettings({required bool translateEnabled, required ValueChanged<bool> onTranslateChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: ChatifyColors.transparent,
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            mouseCursor: SystemMouseCursors.basic,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () => onTranslateChanged(!translateEnabled),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Icon(Icons.language_rounded, size: 25, color: ChatifyColors.darkGrey),
                  const SizedBox(width: 30),
                  Expanded(child: Text('Перевести сообщение', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
                  CustomSwitch(
                    value: translateEnabled,
                    onChanged: onTranslateChanged,
                    switchWidth: 55,
                    switchHeight: 33,
                    thumbSize: 25,
                    thumbPadding: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 5, bottom: 5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
          child: Center(
            child: Text(
              'Вы можете добавлять только отдельных подписчиков, которые являются вашими контактами.',
              textAlign: TextAlign.center,
              style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, height: 1.5),
            ),
          ),
        ),
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 5, bottom: 5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Material(
            color: ChatifyColors.transparent,
            child: InkWell(
              mouseCursor: SystemMouseCursors.basic,
              splashFactory: NoSplash.splashFactory,
              splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              onTap: () {},
              child: Row(
                children: [
                  Icon(Icons.arrow_forward_rounded, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      'Передача права собственности',
                      style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 10),
        Material(
          color: ChatifyColors.transparent,
          child: InkWell(
            mouseCursor: SystemMouseCursors.basic,
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  SvgPicture.asset(ChatifyVectors.delete, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.danger, BlendMode.srcIn)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      'Удалить канал',
                      style: TextStyle(color: ChatifyColors.danger, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 10),
        Material(
          color: ChatifyColors.transparent,
          child: InkWell(
            mouseCursor: SystemMouseCursors.basic,
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  SvgPicture.asset(ChatifyVectors.dislike, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.danger, BlendMode.srcIn)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      'Пожаловаться на канал',
                      style: TextStyle(color: ChatifyColors.danger, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
