import 'dart:developer';
import 'dart:io';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatify/features/personalization/screens/account/edit_phone_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../api/apis.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../core/enums/snack_bar_position_type.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/devices/device_utility.dart';
import '../../../../utils/popups/dialogs.dart';
import '../../../chat/models/user_model.dart';
import '../../../home/widgets/cards/info_banner_card.dart';
import '../../controllers/user_controller.dart';
import '../../models/social_link_model.dart';
import '../../screens/enter_name_screen.dart';
import '../../screens/profile/add_links_screen.dart';
import '../../screens/profile/profile_intelligence_screen.dart';
import '../../screens/profile/photo_profile_screen.dart';
import '../../screens/profile/reserve_username_screen.dart';
import '../../screens/profile/username_screen.dart';
import '../dialogs/light_dialog.dart';
import '../dialogs/profile_bottom_dialog.dart';

class ProfileForm extends StatefulWidget {
  final UserModel user;
  final String? image;
  final Function(String?) onImagePicked;
  final GlobalKey<FormState> formKey;
  final String status;

  const ProfileForm({
    super.key,
    required this.user,
    required this.image,
    required this.onImagePicked,
    required this.formKey,
    required this.status,
  });

  @override
  State<ProfileForm> createState() => ProfileFormState();
}

class ProfileFormState extends State<ProfileForm> {
  late UserController userController;
  bool _isVisible = false;
  bool isLoadingProfileImage = false;
  bool _showLinksBanner = true;
  double _scale = 1.3;
  String? _profileImageUrl;

  bool get _hasUserLinks {
    return widget.user.links.isNotEmpty;
  }

  String _getSocialNetworkName(String type) {
    switch (type.toLowerCase()) {
      case 'vk':
      case 'vkontakte':
        return 'ВКонтакте';
      case 'ok':
      case 'odnoklassniki':
        return 'Одноклассники';
      default:
        return type;
    }
  }

  @override
  void initState() {
    super.initState();
    userController = Get.find<UserController>();
    Future.delayed(const Duration(milliseconds: 700), () {
      setState(() {
        _isVisible = true;
      });
    });
    _loadProfileImage();
    _loadLinksBannerState();
  }

  void _navigateToProfileScreen() async {
    setState(() {
      _scale = 0;
      _isVisible = false;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    String? imageUrl;

    if (widget.user.image.isNotEmpty) {
      if (widget.user.image.startsWith('http://') || widget.user.image.startsWith('https://')) {
        imageUrl = widget.user.image;
      } else {
        imageUrl = await APIs.getMediaUrl(widget.user.image);
      }
    }

    if (!mounted) return;

    await Navigator.push(context, createPageRoute(PhotoProfileScreen(image: imageUrl, user: widget.user)));

    if (!mounted) return;

    setState(() {
      _scale = 1.3;
      _isVisible = true;
    });
  }

  Future<void> _loadLinksBannerState() async {
    final prefs = await SharedPreferences.getInstance();

    final dismissed = prefs.getBool('profile_links_banner_dismissed') ?? false;

    if (!mounted) return;

    setState(() {
      _showLinksBanner = !dismissed;
    });
  }

  Future<void> _dismissLinksBanner() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('profile_links_banner_dismissed', true);

    if (!mounted) return;

    setState(() {
      _showLinksBanner = false;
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

  @override
  Widget build(BuildContext context) {
    final socialLinks = widget.user.links;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: widget.formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(width: DeviceUtils.getScreenWidth(context), height: DeviceUtils.getScreenHeight(context) * .03),
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Ink(
                      decoration: BoxDecoration(color: ChatifyColors.darkGrey, shape: BoxShape.circle),
                      child: SizedBox(
                        width: DeviceUtils.getScreenHeight(context) * .18,
                        height: DeviceUtils.getScreenHeight(context) * .18,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            widget.image != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(DeviceUtils.getScreenHeight(context) * .1),
                                  child: Image.file(File(widget.image!), width: DeviceUtils.getScreenHeight(context) * .18, height: DeviceUtils.getScreenHeight(context) * .18, fit: BoxFit.cover),
                                )
                              : ClipRRect(
                              borderRadius: BorderRadius.circular(DeviceUtils.getScreenHeight(context) * .1),
                              child: _profileImageUrl != null
                                ? CachedNetworkImage(
                                    width: DeviceUtils.getScreenHeight(context) * .18,
                                    height: DeviceUtils.getScreenHeight(context) * .18,
                                    fit: BoxFit.cover,
                                    imageUrl: _profileImageUrl!,
                                    errorWidget: (context, url, error) => CircleAvatar(
                                      radius: DeviceUtils.getScreenHeight(context) * .075,
                                      backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                      child: SvgPicture.asset(ChatifyVectors.profile, width: DeviceUtils.getScreenHeight(context) * .2, height: DeviceUtils.getScreenHeight(context) * .2),
                                    ),
                                  )
                                : CircleAvatar(
                                    radius: DeviceUtils.getScreenHeight(context) * .1,
                                    backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                    child: SvgPicture.asset(ChatifyVectors.profile, width: DeviceUtils.getScreenHeight(context) * .2, height: DeviceUtils.getScreenHeight(context) * .2),
                                  ),
                                ),
                                Material(
                                  color: ChatifyColors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(80),
                                    splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
                                    highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
                                    onTap: () {
                                      final hasAvatar = widget.image != null || widget.user.image.isNotEmpty;

                                      if (hasAvatar) {
                                        _navigateToProfileScreen();
                                      } else {
                                        showProfileBottomSheet(context, widget.onImagePicked);
                                      }
                                    },
                                    child: Container(
                                      width: DeviceUtils.getScreenHeight(context) * .2,
                                      height: DeviceUtils.getScreenHeight(context) * .2,
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(80)),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: -6,
                                  right: -15,
                                  child: AnimatedScale(
                                    scale: _scale,
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut,
                                    child: AnimatedOpacity(
                                      opacity: _isVisible ? 1 : 0,
                                      duration: const Duration(milliseconds: 500),
                                      curve: Curves.easeInOut,
                                      child: MaterialButton(
                                        elevation: 1,
                                        onPressed: () {
                                          showProfileBottomSheet(context, widget.onImagePicked);
                                        },
                                        shape: const CircleBorder(),
                                        color: colorsController.getColor(colorsController.selectedColorScheme.value),
                                        padding: const EdgeInsets.all(10),
                                        child: const Icon(Icons.camera_alt_outlined, size: 20, color: ChatifyColors.black),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ),
                  ],
                ),
                if (_showLinksBanner && !_hasUserLinks) ...[
                  SizedBox(height: 18),
                  InfoBannerCard(
                    title: 'Добавьте ссылки на подтвержденный профиль',
                    subtitle: 'Помогите людям связаться с вами ВКонтакте и в Одноклассники. ',
                    actionText: 'Добавить ссылку',
                    iconAsset: ChatifyVectors.lamp,
                    onActionTap: () async {
                      Navigator.push(context, createPageRoute(AddLinksScreen(user: widget.user)));
                    },
                    onClose: _dismissLinksBanner,
                  ),
                ],
                SizedBox(height: 18),
                _buildProfileInfo(
                  Icons.person_outline_rounded,
                  S.of(context).name,
                  widget.user.name,
                  ChatifyColors.darkGrey,
                  () {
                    Navigator.push(
                      context,
                      createPageRoute(
                        EnterNameScreen(
                          initialName: widget.user.name,
                          onSave: (newName) async {
                            widget.user.name = newName;

                            await APIs.updateUserInfo();

                            if (mounted) {
                              setState(() {});
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
                _buildProfileInfo(Icons.info_outline, S.of(context).info, widget.user.about, ChatifyColors.darkGrey, () {
                  Navigator.push(context, createPageRoute(ProfileIntelligenceScreen(user: widget.user)));
                }),
                _buildProfileInfo(
                  Icons.alternate_email_outlined,
                  widget.user.username.trim().isNotEmpty ? 'Имя пользователя зарезервировано' : S.of(context).username,
                  widget.user.username.trim().isNotEmpty ? '@${widget.user.username.trim()}' : 'Зарезервируйте имя пользователя',
                  colorsController.getColor(colorsController.selectedColorScheme.value),
                  valueColor: widget.user.username.trim().isNotEmpty ? ChatifyColors.darkGrey : colorsController.getColor(colorsController.selectedColorScheme.value),
                  () {
                    final username = widget.user.username.trim();

                    if (username.isNotEmpty) {
                      Navigator.push(context, createPageRoute(UsernameScreen(user: widget.user)));
                    } else {
                      Navigator.push(context,createPageRoute(ReserveUsernameScreen(user: widget.user)));
                    }
                  },
                ),
                _buildProfileInfo(Icons.phone_android, S.of(context).phone, widget.user.phoneNumber, ChatifyColors.darkGrey, () {
                  Navigator.push(context, createPageRoute(EditPhoneScreen(user: widget.user)));
                }),
                _buildProfileInfo(Icons.mail_outline_rounded, S.of(context).email, widget.user.email, ChatifyColors.darkGrey, () {
                  Clipboard.setData(ClipboardData(text: widget.user.email));

                  CustomIconSnackBar.showAnimatedSnackBar(
                    context,
                    S.of(context).emailCopied,
                    icon: const Icon(BootstrapIcons.check_circle),
                    iconColor: ChatifyColors.success,
                    position: SnackBarPositionType.bottom,
                    offset: 20,
                  );
                }),
                if (socialLinks.isEmpty)
                  _buildProfileInfo(Icons.link, S.of(context).links, S.of(context).addLinks, colorsController.getColor(colorsController.selectedColorScheme.value), () {
                    Navigator.push(context, createPageRoute(AddLinksScreen(user: widget.user)));
                  })
                else
                  _buildSocialLinksContainer(context, socialLinks),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialLinksContainer(BuildContext context, List<SocialLinkModel> links) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 20, right: 10, top: 12, bottom: 12),
      decoration: BoxDecoration(
        color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.link_rounded, size: 28, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.of(context).links, style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 17, fontWeight: FontWeight.w400)),
                const SizedBox(height: 6),
                for (int i = 0; i < links.length; i++) ...[
                  _buildSocialLinkItem(context, links[i]),
                  if (i < links.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialLinkItem(BuildContext context, SocialLinkModel link) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final uri = Uri.tryParse(link.url);

        if (uri == null) return;

        await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
      child: Row(
        children: [
          Expanded(
            child: Text(
              _getSocialNetworkName(link.type),
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 28, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey),
        ],
      ),
    );
  }

  Widget _buildProfileInfo(IconData icon, String title, String subtitle, Color? color, VoidCallback? onTap, {Color? valueColor, String placeholder = ''}) {
    final bool hasSubtitle = subtitle.trim().isNotEmpty;

    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                height: 30,
                child: Icon(icon, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
              ),
              const SizedBox(width: 25),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, overflow: TextOverflow.ellipsis), maxLines: 1),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: MediaQuery.of(context).size.width - 100,
                      child: Text(
                        hasSubtitle ? subtitle : placeholder,
                        style: TextStyle(color: hasSubtitle ? (valueColor ?? color) : colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeSm),
                        softWrap: true, overflow: TextOverflow.visible,
                      ),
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
}

