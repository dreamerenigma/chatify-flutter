import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatify/features/personalization/screens/account/access_keys_screen.dart';
import 'package:chatify/features/personalization/screens/account/email_address_screen.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../api/apis.dart';
import '../../../../data/settings_data.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/devices/device_utility.dart';
import '../../../../utils/popups/dialogs.dart';
import '../../../chat/models/user_model.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import '../../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../../controllers/language_controller.dart';
import '../../widgets/dialogs/add_user_bottom_dialog.dart';
import '../../widgets/dialogs/center_accounts_bottom_dialog.dart';
import '../../widgets/dialogs/light_dialog.dart';
import '../profile/profile_screen.dart';
import '../qr_code/qr_code_screen.dart';

class SettingsScreen extends StatefulWidget {
  final UserModel user;

  const SettingsScreen({
    super.key,
    required this.user,
  });

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  final box = GetStorage();
  late final Rx<UserModel> user;
  final TextEditingController searchController = TextEditingController();
  final LanguagesController languageController = Get.put(LanguagesController());
  FocusNode searchFocusNode = FocusNode();
  bool isSearching = false;
  bool showFirst = true;
  bool showSecond = true;
  bool isLoadingProfileImage = false;
  String? _profileImageUrl;

  List<String> filteredSettingsOptions = [];
  List<String> settingsOptions = [
    'Account',
    'Privacy',
    'Lists',
    'Favorite',
    'Chats',
    'Notifications',
    'Data storage',
    'Parental controls',
    'Special features',
    'Application language',
    'Help',
    'Invite friend',
  ];

  @override
  void initState() {
    super.initState();
    user = widget.user.obs;
    filteredSettingsOptions.addAll(settingsOptions);
    _loadState();
    _loadProfileImage();
  }

  void onSearchChanged(String query) {
    setState(() {
      filteredSettingsOptions = settingsOptions.where((option) => option.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  void toggleSearch() {
    setState(() {
      isSearching = !isSearching;
      if (isSearching) {
        searchFocusNode.requestFocus();
      } else {
        filteredSettingsOptions.clear();
        filteredSettingsOptions.addAll(settingsOptions);
        searchController.clear();
      }
    });
  }

  Future<void> _loadState() async {
    bool emailConfirmVisible = box.read('email_confirm_visible') ?? true;
    bool secondBlockVisible = box.read('create_access_key') ?? true;

    setState(() {
      showFirst = emailConfirmVisible;
      showSecond = secondBlockVisible;
    });
  }

  Future<void> _loadProfileImage() async {
    final imagePath = widget.user.image.trim();

    if (imagePath.isEmpty) {
      return;
    }

    if (mounted) {
      setState(() {
        isLoadingProfileImage = true;
      });
    }

    try {
      final url = await APIs.getMediaUrl(imagePath);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = url;
        isLoadingProfileImage = false;
      });
    } catch (e, stackTrace) {
      log('PROFILE IMAGE URL ERROR: $e', stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = null;
        isLoadingProfileImage = false;
      });
    }
  }

  Future<void> _hideFirstShowSecond() async {
    await box.write('email_confirm_visible', false);
    setState(() {
      showFirst = false;
      showSecond = true;
    });
  }

  Future<void> _hideSecond() async {
    await box.write('create_access_key', false);
    setState(() {
      showSecond = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settingsMap = getSettingsOptions(languageController);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          titleSpacing: 0,
          elevation: 0,
          title: isSearching
            ? TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                  selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                  selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                ),
                child: TextField(
                  focusNode: searchFocusNode,
                  cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                  controller: searchController,
                  style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, letterSpacing: 0.5),
                  decoration: InputDecoration(
                    hintText: S.of(context).settingsSearch,
                    hintStyle: TextStyle(fontSize: ChatifySizes.fontSizeMd),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  onChanged: onSearchChanged,
                ),
              )
            : Text(S.of(context).settings, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
          actions: [
            IconButton(
              icon: Icon(isSearching ? CupertinoIcons.clear_circled_solid : Icons.search, size: 25),
              onPressed: toggleSearch,
            ),
          ],
        ),
        body: ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: ScrollbarTheme(
            data: ScrollbarThemeData(thumbColor: WidgetStateProperty.all(ChatifyColors.darkerGrey)),
            child: Scrollbar(
              thickness: 4,
              thumbVisibility: false,
              radius: Radius.circular(12),
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewPadding.bottom + 12),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: ChatifyColors.white,
                        boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
                      ),
                    ),
                    ...[
                      if (showFirst)
                        Obx(() =>
                          _buildEmailConfirm(
                            context,
                            title: S.of(context).confirmByEmail,
                            subtitle: S.of(context).useYourEmailSignInAccountRecover,
                            actionText: S.of(context).addEmailAddress,
                            onActionTap: () async {
                              await Navigator.push(context, createPageRoute(EmailAddressScreen()));
                              _hideFirstShowSecond();
                            },
                            onClose: _hideFirstShowSecond,
                          ),
                        )
                      else if (showSecond)
                        Obx(() =>
                          _buildEmailConfirm(
                            context,
                            title: S.of(context).protectYourAccount,
                            subtitle: S.of(context).signInFaceRecognitionFingerprint,
                            actionText: S.of(context).createAccessKey,
                            onActionTap: () async {
                              await Navigator.push(context, createPageRoute(AccessKeysScreen()));
                              _hideSecond();
                            },
                            onClose: _hideSecond,
                          ),
                        ),
                    ],
                    Stack(
                      children: [
                        Positioned.fill(child: Image.asset(context.isDarkMode ? ChatifyImages.chatBackgroundDark : ChatifyImages.chatBackgroundLight, fit: BoxFit.cover)),
                        Material(
                          color: ChatifyColors.transparent,
                          child: InkWell(
                            splashFactory: NoSplash.splashFactory,
                            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                            onTap: () {
                              Navigator.push(context, createPageRoute(ProfileScreen(user: widget.user)));
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(left: 18, right: 2, top: 14, bottom: 14),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(DeviceUtils.getScreenHeight(context) * .05),
                                    child: CachedNetworkImage(
                                      width: DeviceUtils.getScreenHeight(context) * .08,
                                      height: DeviceUtils.getScreenHeight(context) * .08,
                                      imageUrl: _profileImageUrl ?? '',
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(width: DeviceUtils.getScreenHeight(context) * .1, height: DeviceUtils.getScreenHeight(context) * .1, color: ChatifyColors.blackGrey),
                                      errorWidget: (context, url, error) {
                                        return CircleAvatar(
                                          backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                          child: SvgPicture.asset(ChatifyVectors.profile, width: DeviceUtils.getScreenHeight(context) * .08, height: DeviceUtils.getScreenHeight(context) * .08),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Obx(() {
                                    final currentUser = user.value;

                                    return Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${currentUser.name} ${currentUser.surname}',
                                            style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400),
                                          ),
                                          Text(
                                            currentUser.username.trim().isNotEmpty ? '@${currentUser.username}' : currentUser.status,
                                            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  Row(
                                    children: [
                                      Obx(() {
                                        return IconButton(
                                          onPressed: () {
                                            Dialogs.showCustomDialog(context: context, message: S.of(context).pleaseWait, duration: const Duration(seconds: 1));

                                            Future.delayed(const Duration(seconds: 2), () {
                                              if (!mounted) return;

                                              Navigator.pop(context);
                                              Navigator.push(context, createPageRoute(QrCodeScreen(user: widget.user)));
                                            });
                                          },
                                          icon: Icon(Icons.qr_code, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                                        );
                                      }),
                                      Obx(() {
                                        return IconButton(
                                          onPressed: () {
                                            showAddUserBottomSheet(context, widget.user.image, widget.user.name, widget.user.phoneNumber);
                                          },
                                          icon: Icon(Icons.add_circle_outline_rounded, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                                        );
                                      }),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0),
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(top: 5, bottom: 5),
                      itemCount: filteredSettingsOptions.length,
                      itemBuilder: (context, index) {
                        final optionKey = filteredSettingsOptions[index];
                        final widgetBuilder = settingsMap[optionKey];

                        if (widgetBuilder == null) return const SizedBox.shrink();

                        return Obx(() {
                          final updatedIconColor = colorsController.getColor(colorsController.selectedColorScheme.value);
                          return widgetBuilder(context, updatedIconColor);
                        });
                      },
                    ),
                    CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0),
                    _buildCenterAccounts(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailConfirm(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String actionText,
    required VoidCallback onActionTap,
    required VoidCallback onClose,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: 8, right: 8, top: 8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(color: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.5 * 255).toInt()), borderRadius: BorderRadius.circular(12)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(FluentIcons.shield_task_16_regular, size: 42, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.bold, height: 1.2)),
                  SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w400, height: 1.2),
                      children: [
                        TextSpan(text: subtitle),
                        TextSpan(
                          text: actionText,
                          style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: 15, fontWeight: FontWeight.bold),
                          recognizer: TapGestureRecognizer()..onTap = onActionTap,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onClose,
              child: Icon(Icons.close_rounded, size: 22, color: ChatifyColors.borderSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterAccounts() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        decoration: BoxDecoration(color: ChatifyColors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Material(
          color: ChatifyColors.transparent,
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {
              Dialogs.showCustomDialog(context: context, message: S.of(context).accountDownloadCenter, duration: const Duration(seconds: 1));

              Future.delayed(const Duration(seconds: 1), () {
                if (Navigator.canPop(context)) Navigator.pop(context);

                Future.microtask(() => showCenterAccountsBottomDialog(context));
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(ChatifyImages.logoIS, height: 18),
                  const SizedBox(height: 8),
                  Text(S.of(context).accountCenter, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(S.of(context).manageYourAccountsAppProducts, style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.grey, fontSize: 13, fontWeight: FontWeight.w400)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
