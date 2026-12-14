import 'package:chatify/features/personalization/screens/privacy/privacy_blocked_app_screen.dart';
import 'package:chatify/features/personalization/screens/privacy/privacy_calls_screen.dart';
import 'package:chatify/features/personalization/screens/privacy/privacy_check_screen.dart';
import 'package:chatify/features/personalization/screens/privacy/privacy_extended_screen.dart';
import 'package:chatify/features/personalization/screens/privacy/privacy_groups_screen.dart';
import 'package:chatify/features/personalization/screens/privacy/privacy_photo_profile_screen.dart';
import 'package:chatify/features/personalization/screens/privacy/status_privacy_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../api/apis.dart';
import '../../../../common/widgets/switches/custom_switch.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import '../../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../../widgets/dialogs/light_dialog.dart';
import '../profile/links_screen.dart';
import 'automatic_timer_screen.dart';
import 'blocked_users_screen.dart';
import 'closing_chat_screen.dart';
import 'geolocation_screen.dart';
import 'intelligence_screen.dart';
import 'last_visited_time_screen.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => PrivacyScreenState();
}

class PrivacyScreenState extends State<PrivacyScreen> {
  final storage = GetStorage();
  bool showPrivacyCheck = true;
  bool isReadingReportsEnabled = false;
  bool isEffectCameraEnabled = false;
  bool isLoading = false;
  String privacySubtitleOption = '';
  String selectedPrivacyOption = '';
  String selectedIntelligenceOption = '';
  String selectedTimerOption = '';
  String selectedGroupsOption = '';
  String selectedLinksOption = '';
  String selectedStatusOption = '';

  @override
  void initState() {
    super.initState();
    _loadSwitchState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    privacySubtitleOption = storage.read('selected_last_visit_option_label') ?? S.of(context).myContactsAll;
    selectedPrivacyOption = storage.read('selected_photo_privacy_label') ?? S.of(context).myContacts;
    selectedIntelligenceOption = storage.read('selected_intelligence_privacy_label') ?? S.of(context).myContacts;
    selectedTimerOption = storage.read('selected_automatic_timer_label') ?? S.of(context).off;
    selectedGroupsOption = storage.read('selected_groups_privacy_label') ?? S.of(context).myContacts;
    selectedLinksOption = storage.read('selected_links_option_label') ?? S.of(context).myContacts;
    selectedStatusOption = storage.read('selected_status_option_label') ?? S.of(context).myContacts;
  }

  Future<void> _loadSwitchState() async {
    final readingReportsValue = storage.read('isReadingReportsEnabled');
    final effectCameraValue = storage.read('isEffectCameraEnabled');

    setState(() {
      isReadingReportsEnabled = readingReportsValue ?? false;
      isEffectCameraEnabled = effectCameraValue ?? false;
    });
  }

  void _toggleSwitch(bool value) async {
    setState(() {
      isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      isReadingReportsEnabled = value;
      isLoading = false;
    });

    storage.write('isReadingReportsEnabled', value);
  }

  void _toggleEffectCamera(bool value) async {
    setState(() {
      isEffectCameraEnabled = value;
    });

    storage.write('isEffectCameraEnabled', value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            title: Text(S.of(context).privacy, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.normal)),
            titleSpacing: 0,
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: ScrollbarTheme(
          data: ScrollbarThemeData(thumbColor: WidgetStateProperty.all(ChatifyColors.darkerGrey)),
          child: Scrollbar(
            thickness: 4,
            thumbVisibility: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showPrivacyCheck)
                        _buildPrivacyCheck(
                          context,
                          title: 'Проверка конфиденциальности',
                          subtitle: 'Настройте параметры конфиденциальности. ',
                          actionText: 'Начать проверку',
                          onActionTap: () async {
                            await Navigator.push(context, createPageRoute(PrivacyCheckScreen()));
                          },
                          onClose: () {
                            setState(() {
                              showPrivacyCheck = true;
                            });
                          },
                        ),
                      _buildSectionHeader(S.of(context).visibilityPersonalData, padding: const EdgeInsets.only(left: 25, right: 20, top: 20)),
                      const SizedBox(height: 6),
                      _buildPrivacyItem(S.of(context).lastSeenTimeOnlineStatus, privacySubtitleOption,
                        onTap: () async {
                          final result = await Navigator.push(context, createPageRoute(const LastVisitedTimeScreen()));

                          if (result != null && mounted) {
                            setState(() {
                              privacySubtitleOption = result;
                              storage.write('selected_last_visit_option_label', result);
                            });
                          }
                        },
                      ),
                      _buildPrivacyItem(S.of(context).profilePhoto, selectedPrivacyOption,
                        onTap: () async {
                          final result = await Navigator.push(context, createPageRoute(const PrivacyPhotoProfileScreen()));

                          if (result != null && result is String) {
                            setState(() {
                              selectedPrivacyOption = result;
                              storage.write('selected_photo_privacy_label', result);
                            });
                          }
                        },
                      ),
                      _buildPrivacyItem(S.of(context).info, selectedIntelligenceOption,
                        onTap: () async {
                          final result = await Navigator.push(context, createPageRoute(const IntelligenceScreen()));

                          if (result != null && result is String) {
                            setState(() {
                              selectedIntelligenceOption = result;
                              storage.write('selected_intelligence_privacy_label', result);
                            });
                          }
                        },
                      ),
                      _buildPrivacyItem(S.of(context).links, selectedLinksOption,
                        onTap: () async {
                          final result = await Navigator.push(context, createPageRoute(const LinksScreen()));

                          if (result != null && result is String) {
                            setState(() {
                              selectedLinksOption = result;
                              storage.write('selected_links_option_label', result);
                            });
                          }
                        },
                      ),
                      _buildPrivacyItem(S.of(context).status, selectedStatusOption,
                        onTap: () async {
                          final result = await Navigator.push(context, createPageRoute(const StatusPrivacyScreen()));

                          if (result != null && result is String) {
                            setState(() {
                              selectedStatusOption = result;
                              storage.write('selected_status_option_label', result);
                            });
                          }
                        },
                      ),
                      Material(
                        color: ChatifyColors.transparent,
                        child: InkWell(
                          splashFactory: NoSplash.splashFactory,
                          splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
                          onTap: () {
                            _toggleSwitch(!isReadingReportsEnabled);
                          },
                          child: Container(
                            padding: const EdgeInsets.only(left: 25, right: 20, top: 16, bottom: 25),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(S.of(context).readingReports, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                      Text(S.of(context).disableReadReceiptsSendReceiveNotify, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.3)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 40),
                                isLoading
                                  ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
                                    )
                                  : CustomSwitch(
                                      value: isReadingReportsEnabled,
                                      onChanged: _toggleSwitch,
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
                      CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0),
                      _buildSectionHeader(S.of(context).disappearingMessages, padding: const EdgeInsets.only(left: 25, right: 25, top: 20)),
                      Material(
                        color: ChatifyColors.transparent,
                        child: InkWell(
                          splashFactory: NoSplash.splashFactory,
                          splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
                          onTap: () async {
                            final result = await Navigator.push(context, createPageRoute(const AutomaticTimerScreen()));

                            if (result != null && result is String) {
                              setState(() {
                                selectedTimerOption = result;
                                storage.write('selected_automatic_timer_label', result);
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.only(left: 25, right: 20, top: 16, bottom: 25),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(S.of(context).automaticMessageTimer, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                  ],
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: Text(S.of(context).newChatsMessagesDisappearAccording, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400))),
                                    Text(selectedTimerOption, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0),
                      _buildPrivacyItem(S.of(context).groups, selectedGroupsOption,
                        onTap: () async {
                          final result = await Navigator.push(context, createPageRoute(const PrivacyGroupsScreen()));

                          if (result != null && result is String) {
                            setState(() {
                              selectedGroupsOption = result;
                              storage.write('selected_groups_privacy_label', result);
                            });
                          }
                        },
                      ),
                      Material(
                        color: ChatifyColors.transparent,
                        child: InkWell(
                          splashFactory: NoSplash.splashFactory,
                          splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
                          onTap: () {
                            Navigator.push(context, createPageRoute(const GeolocationScreen()));
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                            child: Text(S.of(context).geodata, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          ),
                        ),
                      ),
                      _buildPrivacyItem(S.of(context).calls, S.of(context).turnOffSoundUnknownNum,
                        onTap: () {
                          Navigator.push(context, createPageRoute(const PrivacyCallsScreen()));
                        },
                      ),
                      _buildPrivacyItem(S.of(context).contacts, 'Заблокированные аккаунты, контакты Chatify', onTap: () {
                        Navigator.push(context, createPageRoute(BlockedUsersScreen(user: APIs.me, blockedUser: const [])));
                      }),
                      _buildPrivacyItem(S.of(context).blockingApp, S.of(context).disabled, onTap: () {
                        Navigator.push(context, createPageRoute(const PrivacyBlockedAppScreen()));
                      }),
                      Material(
                        color: ChatifyColors.transparent,
                        child: InkWell(
                          splashFactory: NoSplash.splashFactory,
                          splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
                          onTap: () {
                            Navigator.push(context, createPageRoute(const ClosingChatScreen()));
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                            child: Text(S.of(context).closingChat, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          ),
                        ),
                      ),
                      Material(
                        color: ChatifyColors.transparent,
                        child: InkWell(
                          splashFactory: NoSplash.splashFactory,
                          splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                          hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.15 * 255).toInt()) : ChatifyColors.steelGrey,
                          onTap: () {
                            _toggleEffectCamera(!isEffectCameraEnabled);
                          },
                          child: Container(
                            padding: const EdgeInsets.only(left: 25, right: 20, top: 16, bottom: 25),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(S.of(context).allowCameraEffects, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                      RichText(
                                        text: TextSpan(
                                          text: S.of(context).useEffectsDuringVideoCalls,
                                          style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                                          children: [
                                            TextSpan(
                                              text: S.of(context).readMore,
                                              style: TextStyle(fontWeight: FontWeight.bold, height: 1.5, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                                              recognizer: TapGestureRecognizer()..onTap = () {},
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  alignment: Alignment.topRight,
                                  child: CustomSwitch(
                                    value: isEffectCameraEnabled,
                                    onChanged: (value) {
                                      _toggleEffectCamera(value);
                                    },
                                    switchWidth: 55,
                                    switchHeight: 33,
                                    thumbSize: 25,
                                    thumbPadding: 3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _buildPrivacyItem(S.of(context).extended, S.of(context).protectIpAddressCallsLinkPreviews,
                        onTap: () {
                          Navigator.push(context, createPageRoute(const PrivacyExtendedScreen()));
                        },
                      ),
                      const SizedBox(height: 5),
                      CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0),
                      _buildPrivacyItem(S.of(context).privacyCheck, S.of(context).manageYourPrivacyChooseSettings,
                        onTap: () {
                          Navigator.push(context, createPageRoute(const PrivacyCheckScreen()));
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {EdgeInsetsGeometry padding = EdgeInsets.zero}) {
    return Padding(
      padding: padding,
      child: Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.darkGrey)),
    );
  }

  Widget _buildPrivacyItem(String title, String subtitle, {void Function()? onTap}) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: context.isDarkMode ? ChatifyColors.darkSlate.withAlpha((0.5 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkSlate.withAlpha((0.5 * 255).toInt()) : ChatifyColors.grey,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.only(left: 25, right: 40, top: 16, bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
              SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyCheck(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String actionText,
    required VoidCallback onActionTap,
    required VoidCallback onClose,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: 12, right: 12, top: 8),
      child: Container(
        padding: EdgeInsets.only(left: 10, right: 8, top: 10, bottom: 10),
        decoration: BoxDecoration(color: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()), borderRadius: BorderRadius.circular(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(ChatifyVectors.lockCheck, width: 34, height: 34, colorFilter: ColorFilter.mode(colorsController.getColor(colorsController.selectedColorScheme.value), BlendMode.srcIn)),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, height: 1.3)),
                  ),
                  SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.4, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black),
                        children: [
                          TextSpan(text: subtitle),
                          TextSpan(text: actionText, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colorsController.getColor(colorsController.selectedColorScheme.value)), recognizer: TapGestureRecognizer()..onTap = onActionTap),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onClose,
              child: Icon(Icons.close_rounded, color: ChatifyColors.darkGrey, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

