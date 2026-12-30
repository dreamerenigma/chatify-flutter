import 'dart:async';
import 'dart:developer';
import 'package:chatify/api/channel_api.dart';
import 'package:chatify/data/channels_data.dart';
import 'package:chatify/features/channel/screens/channel_screen.dart';
import 'package:chatify/features/channel/screens/channels_screen.dart';
import 'package:chatify/features/home/widgets/cards/info_banner_card.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../api/apis.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_keys.dart';
import '../../calls/screens/calls_screen.dart';
import '../../calls/widgets/popups/items/app_popup_menu_item.dart';
import '../../channel/models/channel_model.dart';
import '../../channel/widgets/cards/channel_card.dart';
import '../../channel/widgets/dialogs/create_channel_bottom_sheet_dialog.dart';
import '../../chat/models/user_model.dart';
import '../../chat/models/user_status_model.dart';
import '../../community/screens/communities_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../home/widgets/bars/app_bars/home_app_bar.dart';
import '../../personalization/screens/settings/settings_screen.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/buttons/custom_scale_button.dart';
import '../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../controllers/expanded_controller.dart';
import '../widgets/dialogs/add_status_bottom_dialog.dart';
import '../widgets/widgets/status_header_widget.dart';
import '../widgets/widgets/viewed_status_widget.dart';
import 'status_privacy_screen.dart';

class UpdatesScreen extends StatefulWidget {
  final UserModel user;

  const UpdatesScreen({
    super.key,
    required this.user,
  });

  @override
  UpdatesScreenState createState() => UpdatesScreenState();
}

class UpdatesScreenState extends State<UpdatesScreen> {
  final List<UserModel> searchList = [];
  final expandController = Get.put(ExpandController());
  final box = GetStorage();
  final isExpanded = false.obs;
  final RxList<String> viewedUserIds = <String>[].obs;
  bool isSearching = false;
  bool isLoadingStatus = true;
  bool hasViewedLatestStatus = false;
  bool isLatestStatusesExpanded = true;
  bool isRecommendedExpanded = true;
  bool isInfoBannerDismissed = false;
  bool isLoadingChannels = true;
  int selectedIndex = 2;
  String? _statusImageUrl;
  String? _profileImageUrl;
  List<UserModel> list = [];
  List<ChannelModel> allChannels = [];
  List<ChannelModel> subscribedChannels = [];
  List<ChannelModel> recommendedChannels = channels;
  UserStatusModel? userStatus;
  Timer? _statusExpirationTimer;
  Timer? _statusTimeUpdateTimer;

  @override
  void initState() {
    super.initState();
    _loadStatusImage();
    _loadLatestStatusesExpanded();
    _loadInfoBannerState();
    _loadChannels();
  }

  @override
  void dispose() {
    _statusExpirationTimer?.cancel();
    _statusTimeUpdateTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadLatestStatusesExpanded() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      isLatestStatusesExpanded = prefs.getBool(AppKeys.latestStatusesExpandedKey) ?? true;
    });
  }

  Future<void> _loadStatusImage() async {
    try {
      String? profileImageUrl;

      if (widget.user.image.trim().isNotEmpty) {
        final result = await APIs.mediaService.getUrl(widget.user.image);

        profileImageUrl = result;
      }

      final status = await APIs.getUserStatus(widget.user.id);

      if (status == null || status.type != 'image') {
        if (!mounted) return;

        setState(() {
          userStatus = null;
          _statusImageUrl = null;
          _profileImageUrl = profileImageUrl;
        });

        return;
      }

      final imageUrl = await APIs.mediaService.getUrl(status.mediaPath);

      if (!mounted) return;

      setState(() {
        userStatus = status;
        _statusImageUrl = imageUrl;
        _profileImageUrl = profileImageUrl;
      });

      _startStatusTimers(status);
    } catch (e) {
      log('Ошибка загрузки изображения статуса: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingStatus = false;
        });
      }
    }
  }

  Future<void> _loadInfoBannerState() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      isInfoBannerDismissed = prefs.getBool(AppKeys.updatesInfoBannerDismissedKey) ?? false;
    });
  }

  Future<void> _dismissInfoBanner() async {
    setState(() {
      isInfoBannerDismissed = true;
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(AppKeys.updatesInfoBannerDismissedKey, true);
  }

  Future<void> _loadChannels() async {
    try {
      final result = await ChannelApi.getChannels();

      for (final channel in result) {
        log('Channel: ${channel.name}, ownerId: ${channel.ownerId}');
      }

      if (!mounted) return;

      setState(() {
        allChannels = result;
        isLoadingChannels = false;
      });
    } catch (e) {
      log('Ошибка загрузки каналов: $e');

      if (!mounted) return;

      setState(() {
        isLoadingChannels = false;
      });
    }
  }

  Future<void> _openCreateChannel() async {
    final result = await showCreateChannelBottomSheet(
      context,
      widget.user,
    );

    if (!mounted) return;

    if (result == true) {
      await _loadChannels();
    }
  }

  void _startStatusTimers(UserStatusModel status) {
    _statusExpirationTimer?.cancel();
    _statusTimeUpdateTimer?.cancel();

    final remaining = status.expiresAt.difference(DateTime.now());

    if (remaining.isNegative || remaining == Duration.zero) {
      _removeExpiredStatus();
      return;
    }

    _statusExpirationTimer = Timer(
      remaining,
      _removeExpiredStatus,
    );

    _statusTimeUpdateTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) {
        if (!mounted || userStatus == null) return;

        setState(() {});
      },
    );
  }

  void markStatusAsViewed(String userId) {
    if (!viewedUserIds.contains(userId)) {
      viewedUserIds.add(userId);
    }
  }

  void _removeExpiredStatus() {
    _statusExpirationTimer?.cancel();
    _statusTimeUpdateTimer?.cancel();

    if (!mounted) return;

    setState(() {
      userStatus = null;
      _statusImageUrl = null;
    });
  }

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
    switch (index) {
      case 0:
        Navigator.push(context, createPageRoute(HomeScreen(user: widget.user)));
        break;
      case 1:
        break;
      case 2:
        Navigator.push(context, createPageRoute(CommunitiesScreen(user: widget.user)));
        break;
      case 3:
        Navigator.push(context, createPageRoute(CallsScreen(user: widget.user)));
        break;
      default:
        break;
    }
  }

  void toggleExpanded() {
    isExpanded.value = !isExpanded.value;
    box.write('isExpanded', isExpanded.value);
  }

  @override
  Widget build(BuildContext context) {
    final myChannels = allChannels.where((channel) => channel.ownerId == widget.user.id).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return GestureDetector(
      onTap: () {
        if (isSearching) {
          setState(() {
            isSearching = false;
          });
        }
      },
      child: Scaffold(
        appBar: HomeAppBar(
          isSearching: isSearching,
          onSearch: (val) {
            searchList.clear();
            for (var i in list) {
              if (i.name.toLowerCase().contains(val.toLowerCase()) || i.email.toLowerCase().contains(val.toLowerCase())) {
                searchList.add(i);
              }
              setState(() {
                searchList;
              });
            }
          },
          onQrScan: () {},
          onToggleSearch: () {
            setState(() {
              isSearching = !isSearching;
            });
          },
          showHomeIcon: false,
          hintText: S.of(context).settingsSearch,
          selectedIndex: selectedIndex,
          title: Text('Актуальное'),
          popupMenuButton: TooltipTheme(
            data: TooltipThemeData(decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, borderRadius: BorderRadius.circular(8))),
            child: Theme(
              data: Theme.of(context).copyWith(splashColor: ChatifyColors.darkerGrey, highlightColor: ChatifyColors.darkerGrey, hoverColor: ChatifyColors.darkerGrey),
              child: PopupMenuButton<int>(
                tooltip: S.of(context).more,
                position: PopupMenuPosition.under,
                offset: const Offset(-8, 0),
                menuPadding: EdgeInsets.symmetric(vertical: 4),
                constraints: const BoxConstraints(minWidth: 0, maxWidth: 320),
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
                      text: 'Создать канал',
                      onTap: () {
                        Navigator.pop(context);
                        _openCreateChannel();
                      },
                    ),
                  ),
                  PopupMenuItem(
                    value: 2,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AppPopupMenuItem(
                      text: S.of(context).confidentialityStatus,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(context, createPageRoute(const StatusPrivacyScreen()));
                      },
                    ),
                  ),
                  PopupMenuItem(
                    value: 3,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AppPopupMenuItem(
                      text: 'Общий',
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  PopupMenuItem(
                    value: 4,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AppPopupMenuItem(
                      text: S.of(context).settings,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(context, createPageRoute(SettingsScreen(user: widget.user)));
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isInfoBannerDismissed)
                  InfoBannerCard(
                    subtitle: 'Теперь вкладка Обновления содержит разделы Статус и Каналы. ',
                    actionText: 'Найти каналы.',
                    padding: EdgeInsetsGeometry.symmetric(horizontal: 8, vertical: 6),
                    iconAsset: ChatifyVectors.channelsFilled,
                    iconSize: 30,
                    onActionTap: () {},
                    onClose: _dismissInfoBanner,
                  ),
                Padding(
                  padding: const EdgeInsets.only(left: 14, right: 14, top: 12, bottom: 8),
                  child: Text('Статус', style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
                ),
                StatusHeaderWidget(user: widget.user, userStatus: userStatus, statusImageUrl: _statusImageUrl, profileImageUrl: _profileImageUrl, onAddStatus: () => showAddStatusBottomDialog(context, widget.user)),
                Obx(() => viewedUserIds.isNotEmpty ? ViewedStatusWidget(expandController: expandController, colorsController: colorsController) : const SizedBox.shrink()),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Скрытые обновления',
                              style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_down_rounded, size: 23, color: ChatifyColors.darkGrey),
                        ],
                      ),
                      CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 7, bottom: 15),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 14, right: 5, top: 15, bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text('Каналы', style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
                          Spacer(),
                          if (myChannels.isEmpty)
                            Material(
                              color: ChatifyColors.transparent,
                              child: InkWell(
                                splashFactory: NoSplash.splashFactory,
                                borderRadius: BorderRadius.circular(20),
                                splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                                highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                                hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                                onTap: () {
                                  _openCreateChannel();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                                  child: Icon(Icons.add_rounded, size: 28, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black),
                                ),
                              ),
                            ),
                          if (!isLoadingChannels && myChannels.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Material(
                                color: ChatifyColors.transparent,
                                child: InkWell(
                                  splashFactory: NoSplash.splashFactory,
                                  borderRadius: BorderRadius.circular(35),
                                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                                  onTap: () {
                                    Navigator.push(context, createPageRoute(ChannelsScreen(user: widget.user)));
                                  },
                                  child: Ink(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.grey, borderRadius: BorderRadius.circular(35)),
                                    child: const Text('Смотреть', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (!isLoadingChannels && myChannels.isEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: Text(
                            'Будьте в курсе событий, которые вас интересуют. Ниже вы найдете каналы, на которые можно подписаться.',
                            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isLoadingChannels)
                      ScrollConfiguration(
                        behavior: NoGlowScrollBehavior(),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.only(left: 4, right: 4, bottom: 8),
                          itemCount: myChannels.length,
                          itemBuilder: (context, index) {
                            final channel = myChannels[index];

                            return ChannelCard(
                              channel: channel,
                              currentUserId: widget.user.id,
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => ChannelScreen(channel: channel, user: widget.user)));
                              },
                            );
                          },
                        ),
                      ),
                    StatefulBuilder(
                      builder: (context, setState) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 14, right: 14, bottom: 12),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  setState(() {
                                    isRecommendedExpanded = !isRecommendedExpanded;
                                  });
                                },
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Рекомендуемые каналы',
                                        style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                      ),
                                    ),
                                    AnimatedRotation(
                                      turns: isRecommendedExpanded ? 0 : 0.5,
                                      duration: const Duration(milliseconds: 250),
                                      curve: Curves.easeInOut,
                                      child: const Icon(Icons.keyboard_arrow_up_rounded, size: 23, color: ChatifyColors.darkGrey),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              child: isRecommendedExpanded
                                ? ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: recommendedChannels.length,
                                    itemBuilder: (context, index) {
                                      final channel = recommendedChannels[index];

                                      return ChannelCard(channel: channel, isSubscribed: false, onTap: () {}, onSubscribe: () {});
                                    },
                                  )
                                : const SizedBox(width: double.infinity),
                            ),
                          ],
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 14, right: 14, top: 8, bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomScaleButton(
                            onPressed: () {},
                            icon: SvgPicture.asset(ChatifyVectors.apps, width: 17, height: 17, colorFilter: ColorFilter.mode( colorsController.getColor(colorsController.selectedColorScheme.value), BlendMode.srcIn)),
                            label: Text(
                              'Показать больше',
                              style: TextStyle(
                                color: colorsController.getColor(colorsController.selectedColorScheme.value),
                                fontSize: ChatifySizes.fontSizeMd,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              splashFactory: NoSplash.splashFactory,
                              foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withValues(alpha: 0.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              side: BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.darkGrey),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                          ),
                          const SizedBox(height: 8),
                          CustomScaleButton(
                            onPressed: () {
                              _openCreateChannel();
                            },
                            icon: Icon(Icons.add_rounded, size: 20, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                            label: Text(
                              'Создать канал',
                              style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                            ),
                            style: OutlinedButton.styleFrom(
                              splashFactory: NoSplash.splashFactory,
                              foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withValues(alpha: 0.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              side: BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.darkGrey),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 150),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
