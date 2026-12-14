import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import 'package:get_storage/get_storage.dart';
import '../../../common/widgets/switches/custom_switch.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../routes/custom_page_route.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/dialogs/custom_dialog.dart';
import '../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../../utils/widgets/tiles/custom_list_tile.dart';
import '../controllers/current_group_controller.dart';
import 'change_group_admins_screen.dart';

class GroupPermissionsScreen extends StatefulWidget {
  const GroupPermissionsScreen({super.key});

  @override
  State<GroupPermissionsScreen> createState() => _GroupPermissionsScreenState();
}

class _GroupPermissionsScreenState extends State<GroupPermissionsScreen> {
  final box = GetStorage();
  bool isEditSettingsGroup = false;
  bool isSendMessages = false;
  bool isAddOtherParticipant = false;
  bool isInviteLinkQR = false;
  bool isVerifyNewParticipant = false;
  bool isSendHistoryMessage = false;

  @override
  void initState() {
    super.initState();
    isEditSettingsGroup = box.read('isEditSettingsGroup') ?? false;
    isSendMessages = box.read('isSendMessages') ?? false;
    isAddOtherParticipant = box.read('isAddOtherParticipant') ?? false;
    isInviteLinkQR = box.read('isInviteLinkQR') ?? false;
    isVerifyNewParticipant = box.read('isVerifyNewParticipant') ?? false;
    isSendHistoryMessage = box.read('isSendHistoryMessage') ?? false;
  }

  void _saveSwitchState(String key, bool value) {
    box.write(key, value);
  }

  void _setAddOtherParticipant(bool value) {
    if (value) {
      setState(() {
        isAddOtherParticipant = true;
        _saveSwitchState('isAddOtherParticipant', true);
      });
      return;
    }

    if (!isAddOtherParticipant) return;

    showCustomDialog(
      context,
      title: 'Ссылка на группу будет сброшена',
      subtitle: 'Люди не смогут присоединиться к этой группе по текущей ссылке. ''Будет создана новая ссылка, доступная только для администраторов.',
      confirmText: S.of(context).ok,
      onConfirm: () async {
        if (!mounted) return;

        setState(() {
          isAddOtherParticipant = false;
          _saveSwitchState('isAddOtherParticipant', false);
        });
      },
      successMessage: 'Ссылка сброшена',
    );
  }

  void _setInviteLinkQR(bool value) {
    setState(() {
      isInviteLinkQR = value;
      _saveSwitchState('isInviteLinkQR', value);
    });
  }

  void _setVerifyNewParticipant(bool value) {
    if (value) {
      setState(() {
        isVerifyNewParticipant = !isVerifyNewParticipant;
        _saveSwitchState('isVerifyNewParticipant', isVerifyNewParticipant);
      });

      if (!isVerifyNewParticipant) return;

      showCustomDialog(
        context,
        title: 'Одобрить все запросы на вступление в эту группу?',
        subtitle: 'Если отключить эту настройку, все запросы на вступление в группу будут автоматически одобрены.',
        confirmText: S.of(context).ok,
        onConfirm: () async {
          if (!mounted) return;

          setState(() {
            isVerifyNewParticipant = false;
            _saveSwitchState('isVerifyNewParticipant', false);
          });
        },
        successMessage: 'Запросы одобрены',
      );

      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shadowColor = context.isDarkMode ? ChatifyColors.white.withAlpha((0.1 * 255).toInt()) : ChatifyColors.black.withAlpha((0.1* 255).toInt());
    final CurrentGroupController controller = Get.find<CurrentGroupController>();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(color: ChatifyColors.white, boxShadow: [BoxShadow(color: shadowColor, spreadRadius: 0, blurRadius: 0.5, offset: const Offset(0, 0.5))]),
          child: AppBar(
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            title: Obx(() {
              final group = controller.currentGroup;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.of(context).groupPermissions, style: TextStyle(color: ChatifyColors.borderSecondary, fontSize: 17, fontWeight: FontWeight.w400)),
                  Text(group?.groupName ?? '', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ],
              );
            }),
            elevation: 0,
            titleSpacing: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
              onPressed: () {
                Navigator.pop(context);
              },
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
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 16, top: 12),
                child: Text(S.of(context).participantsCan, style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontWeight: FontWeight.w400)),
              ),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    setState(() {
                      isEditSettingsGroup = !isEditSettingsGroup;
                      _saveSwitchState('isEditSettingsGroup', isEditSettingsGroup);
                    });
                  },
                  child: CustomListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: SvgPicture.asset(ChatifyVectors.pencilOutline, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(S.of(context).changeSettingsGroup, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400))),
                        CustomSwitch(
                          value: isEditSettingsGroup,
                          onChanged: (bool value) {
                            setState(() {
                              isEditSettingsGroup = value;
                              _saveSwitchState('isEditSettingsGroup', value);
                            });
                          },
                          switchWidth: 55,
                          switchHeight: 33,
                          thumbSize: 25,
                          thumbPadding: 3,
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(right: 40),
                      child: Text(S.of(context).groupIncludes, style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontWeight: FontWeight.w400)),
                    ),
                  ),
                ),
              ),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    setState(() {
                      isSendMessages = !isSendMessages;
                      _saveSwitchState('isSendMessages', isSendMessages);
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12, top: 6, bottom: 6),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SvgPicture.asset(ChatifyVectors.messageOutline, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                      title: Padding(
                        padding: const EdgeInsets.only(right: 40),
                        child: Text('Отправлять новые сообщения', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                      ),
                      trailing: CustomSwitch(
                        value: isSendMessages,
                        onChanged: (bool value) {
                          setState(() {
                            isSendMessages = value;
                            _saveSwitchState('isSendMessages', value);
                          });
                        },
                        switchWidth: 55,
                        switchHeight: 33,
                        thumbSize: 25,
                        thumbPadding: 3,
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    _setAddOtherParticipant(!isAddOtherParticipant);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12, top: 6, bottom: 6),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person_add_alt_outlined, color: ChatifyColors.darkGrey),
                      title: Padding(
                        padding: const EdgeInsets.only(right: 40),
                        child: Text(S.of(context).addOtherParticipants, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                      ),
                      trailing: CustomSwitch(
                        value: isAddOtherParticipant,
                        onChanged: _setAddOtherParticipant,
                        switchWidth: 55,
                        switchHeight: 33,
                        thumbSize: 25,
                        thumbPadding: 3,
                      ),
                    ),
                  ),
                ),
              ),
              if (isAddOtherParticipant)
                Material(
                  color: ChatifyColors.transparent,
                  child: InkWell(
                    splashFactory: NoSplash.splashFactory,
                    splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    onTap: () {
                      if (!isInviteLinkQR) {
                        _setInviteLinkQR(true);
                        return;
                      }

                      setState(() {
                        isInviteLinkQR = !isInviteLinkQR;
                        _saveSwitchState('isInviteLinkQR', isInviteLinkQR);
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 12, top: 6, bottom: 6),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.link, color: ChatifyColors.darkGrey),
                        title: Padding(
                          padding: const EdgeInsets.only(right: 40),
                          child: Text('Приглашать по ссылке или QR-коду', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                        ),
                        trailing: CustomSwitch(
                          value: isInviteLinkQR,
                          onChanged: _setInviteLinkQR,
                          switchWidth: 55,
                          switchHeight: 33,
                          thumbSize: 25,
                          thumbPadding: 3,
                        ),
                      ),
                    ),
                  ),
                ),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    setState(() {
                      isSendHistoryMessage = !isSendHistoryMessage;
                      _saveSwitchState('isSendHistoryMessage', isSendHistoryMessage);
                    });
                  },
                  child: CustomListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: SvgPicture.asset(ChatifyVectors.refreshTime, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Padding(
                          padding: const EdgeInsets.only(right: 40),
                          child: Text('Отправить историю сообщений', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                        )),
                        CustomSwitch(
                          value: isSendHistoryMessage,
                          onChanged: (bool value) {
                            setState(() {
                              isSendHistoryMessage = value;
                              _saveSwitchState('isSendHistoryMessage', value);
                            });
                          },
                          switchWidth: 55,
                          switchHeight: 33,
                          thumbSize: 25,
                          thumbPadding: 3,
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(right: 40),
                      child: Text('Разрешить участникам отправлять прошлые сообщения новым участникам.', style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontWeight: FontWeight.w400, height: 1.5)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 16),
                child: Text(S.of(context).adminsCan, style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey,
                )),
              ),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    _setVerifyNewParticipant(!isVerifyNewParticipant);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12, top: 6, bottom: 6),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SvgPicture.asset(ChatifyVectors.personTime, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                      title: Text(S.of(context).confirmNewMembers, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                      trailing: CustomSwitch(
                        value: isVerifyNewParticipant,
                        onChanged: _setVerifyNewParticipant,
                        switchWidth: 55,
                        switchHeight: 33,
                        thumbSize: 25,
                        thumbPadding: 3,
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(right: 40),
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                            children: [
                              TextSpan(
                                text: S.of(context).enabledAdminsJoinGroup,
                                style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontWeight: FontWeight.w400),
                              ),
                              TextSpan(text: S.of(context).readMore, style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontWeight: FontWeight.w600, height: 1.5, decoration: TextDecoration.none),
                                recognizer: TapGestureRecognizer()..onTap = () {},
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 12),
                child: Text('Админы группы', style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey)),
              ),
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () {
                    Navigator.push(context, createPageRoute(ChangeGroupAdminsScreen()));
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12, top: 6, bottom: 6),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SvgPicture.asset(ChatifyVectors.personTime, width: 24, height: 24, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                      title: Text('Изменить админов группы', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(right: 40),
                        child: Text('Вы', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

