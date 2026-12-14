import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../../api/apis.dart';
import '../../../../../core/enums/tooltip_position_type.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../../../../../utils/constants/app_vectors.dart';
import '../../../../../utils/devices/device_utility.dart';
import '../../../../../utils/popups/custom_tooltip.dart';
import '../../../../chat/models/user_model.dart';
import '../../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../dialogs/settings_dialog.dart';

class SideNavBar extends StatefulWidget {
  final UserModel user;
  final int selectedIndex;
  final Function(int) onItemTapped;
  final bool isMenuExpanded;
  final VoidCallback toggleMenu;
  final bool isCalling;

  const SideNavBar({
    super.key,
    required this.user,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.isMenuExpanded,
    required this.toggleMenu,
    required this.isCalling,
  });

  @override
  State<SideNavBar> createState() => SideNavBarState();
}

class SideNavBarState extends State<SideNavBar> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;
  late AnimationController _pulseController;
  bool isRotated = false;
  bool _isLoadingProfileImage = false;
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: Duration(milliseconds: 300));
    _rotationAnimation = Tween<double>(begin: 0.0, end: 3.14159).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));
    _pulseController = AnimationController(vsync: this, duration: Duration(seconds: 1))..repeat(reverse: true);
    APIs.loadUserDataFromFirestore();
    _loadProfileImage();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileImage() async {
    final imagePath = widget.user.image.trim();

    if (imagePath.isEmpty) {
      return;
    }

    if (mounted) {
      setState(() {
        _isLoadingProfileImage = true;
      });
    }

    try {
      final url = await APIs.getMediaUrl(imagePath);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = url;
        _isLoadingProfileImage = false;
      });
    } catch (e, stackTrace) {
      log('PROFILE IMAGE URL ERROR: $e', stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = null;
        _isLoadingProfileImage = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      width: widget.isMenuExpanded ? 220 : 52,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.grey.withAlpha((0.1 * 255).toInt())),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, top: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMenu(svgPath: ChatifyVectors.menu, isActive: widget.selectedIndex == -1, duration: Duration(milliseconds: 300)),
                SizedBox(height: 8),
                _buildIconButton(svgPath: ChatifyVectors.messageOutline, activeSvgPath: ChatifyVectors.messageFilled, index: 0, size: 22, label: S.of(context).chats),
                SizedBox(height: 2),
                _buildIconButton(svgPath: ChatifyVectors.calls, activeSvgPath: ChatifyVectors.callsFilled, index: 1, size: 20, label: S.of(context).calls),
                SizedBox(height: 2),
                _buildIconButton(svgPath: ChatifyVectors.status, activeSvgPath: ChatifyVectors.statusFilled, index: 2, label: S.of(context).status),
                SizedBox(height: 2),
                _buildIconButton(svgPath: ChatifyVectors.communitiesOutline, activeSvgPath: ChatifyVectors.communities, index: 3, size: 20, label: S.of(context).communities),
              ],
            ),
          ),
          Expanded(child: SizedBox.shrink()),
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, top: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildIconButton(svgPath: ChatifyVectors.star, activeSvgPath: ChatifyVectors.starFilled, index: 4, size: 20, label: S.of(context).featuredMessages, spacing: 13, leftPadding: 13),
                SizedBox(height: 2),
                _buildIconButton(svgPath: ChatifyVectors.archive, index: 5, size: 20, label: S.of(context).chatArchive, spacing: 13, leftPadding: 14),
                SizedBox(height: 8),
                SizedBox(width: widget.isMenuExpanded ? double.infinity : 32, child: Divider(height: 1, thickness: 1, color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.buttonDisabled)),
                SizedBox(height: 8),
                _buildIconButton(
                  svgPath: ChatifyVectors.settingsOutline,
                  index: 6,
                  size: 19,
                  label: S.of(context).settings,
                  spacing: 9,
                  onTap: () {
                    final RenderBox renderBox = context.findRenderObject() as RenderBox;
                    final position = renderBox.localToGlobal(Offset.zero);

                    showSettingsDialog(context, widget.user, position, initialIndex: 0);
                  },
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.only(left: 4, right: 4, top: 6, bottom: 6), child: _buildAvatar(widget.user)),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required String svgPath,
    String? activeSvgPath,
    required int index,
    double size = 22,
    VoidCallback? onTap,
    String? label,
    double spacing = 12,
    double leftPadding = 12,
  }) {
    bool isActive = widget.selectedIndex == index;

    String tooltipMessage;
    switch (index) {
      case 0:
        tooltipMessage = S.of(context).chats;
        break;
      case 1:
        tooltipMessage = S.of(context).calls;
        break;
      case 2:
        tooltipMessage = S.of(context).status;
        break;
      case 3:
        tooltipMessage = S.of(context).communities;
        break;
      case 4:
        tooltipMessage = S.of(context).favoriteMessages;
        break;
      case 5:
        tooltipMessage = S.of(context).archivedChats;
        break;
      case 6:
        tooltipMessage = S.of(context).settings;
        break;
      default:
        tooltipMessage = 'Иконка $index';
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: ChatifyColors.transparent,
        child: InkWell(
          mouseCursor: SystemMouseCursors.basic,
          splashColor: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.darkGrey.withAlpha((0.1 * 255).toInt()),
          highlightColor: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.darkGrey.withAlpha((0.1 * 255).toInt()),
          borderRadius: BorderRadius.circular(ChatifySizes.borderRadiusMd),
          onTap: () {
            log('🔥 INKWELL CLICK: index = $index');

            if (onTap != null) {
              onTap();
            } else {
              log('➡️ onItemTapped($index)');
              widget.onItemTapped(index);
            }
          },
          child: CustomTooltip(
            message: tooltipMessage,
            verticalOffset: -75,
            horizontalOffset: 30,
            position: TooltipPositionType.bottom,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  width: widget.isMenuExpanded ? 220 : 52,
                  height: 36,
                  decoration: BoxDecoration(color: isActive ? context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.buttonDisabled.withAlpha((0.5 * 255).toInt()) : ChatifyColors.transparent, borderRadius: BorderRadius.circular(8)),
                  padding: EdgeInsets.only(left: leftPadding),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        isActive && activeSvgPath != null ? activeSvgPath : svgPath,
                        width: size,
                        height: size,
                        colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, BlendMode.srcIn),
                        fit: BoxFit.contain,
                      ),
                      if (widget.isMenuExpanded && label != null) ...[
                        SizedBox(width: spacing),
                        Flexible(
                          fit: FlexFit.tight,
                          child: Text(
                            label,
                            style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isActive)
                  Positioned(
                    left: 0,
                    top: 8,
                    bottom: 8,
                    child: Container(width: 2.5, decoration: BoxDecoration(color: colorsController.getColor(colorsController.selectedColorScheme.value), borderRadius: BorderRadius.circular(2))),
                  ),
                if (index == 1 && widget.isCalling)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (_, child) {
                        double size = 12 + (_pulseController.value * 6);
                        double opacity = 1 - _pulseController.value;

                        return SizedBox(
                          width: 20,
                          height: 20,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: size,
                                height: size,
                                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ChatifyColors.green.withAlpha((opacity * 255).toInt()), width: 2)),
                              ),
                              Container(width: 12, height: 12, decoration: const BoxDecoration(shape: BoxShape.circle, color: ChatifyColors.green)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenu({String? svgPath, required bool isActive, required Duration duration}) {
    return CustomTooltip(
      verticalOffset: -75,
      horizontalOffset: 30,
      position: TooltipPositionType.bottom,
      message: S.of(context).openNavigation,
      child: Material(
        color: ChatifyColors.transparent,
        child: InkWell(
          mouseCursor: SystemMouseCursors.basic,
          splashColor: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.grey,
          highlightColor: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.grey,
          borderRadius: BorderRadius.circular(ChatifySizes.borderRadiusMd),
          onTap: () {
            setState(() {
              isRotated = !isRotated;
              if (isRotated) {
                _animationController.forward();
              } else {
                _animationController.reverse();
              }
              widget.toggleMenu();
            });
          },
          child: Container(
            width: widget.isMenuExpanded ? 220 : 52,
            height: 36,
            padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      child: AnimatedBuilder(
                        animation: _rotationAnimation,
                        builder: (context, child) {
                          return Transform(alignment: Alignment.center, transform: Matrix4.rotationY(_rotationAnimation.value), child: child);
                        },
                        child: SvgPicture.asset(svgPath!, width: 14, height: 14, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, BlendMode.srcIn)),
                      ),
                    ),
                    if (widget.isMenuExpanded) ...[
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          S.of(context).menu,
                          style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                if (isActive)
                  Positioned(
                    left: 0,
                    top: 8,
                    bottom: 8,
                    child: Container(width: 2.5, decoration: BoxDecoration(color: colorsController.getColor(colorsController.selectedColorScheme.value), borderRadius: BorderRadius.circular(2))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(UserModel user) {
    return CustomTooltip(
      verticalOffset: -40,
      horizontalOffset: 30,
      message: S.of(context).profile,
      child: Material(
        color: ChatifyColors.transparent,
        child: InkWell(
          onTap: () {
            final RenderBox renderBox = context.findRenderObject() as RenderBox;
            final position = renderBox.localToGlobal(Offset.zero);

            showSettingsDialog(context, widget.user, position);
          },
          mouseCursor: SystemMouseCursors.basic,
          borderRadius: BorderRadius.circular(ChatifySizes.borderRadiusMd),
          splashColor: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.grey,
          highlightColor: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.grey,
          child: Container(
            width: widget.isMenuExpanded ? 220 : 52,
            height: 36,
            padding: const EdgeInsets.only(left: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(DeviceUtils.getScreenHeight(context) * .2),
                  child: CachedNetworkImage(
                    width: 24,
                    height: 24,
                    imageUrl: _profileImageUrl ?? '',
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                      CircleAvatar(
                        backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                        foregroundColor: ChatifyColors.white,
                        child: SvgPicture.asset(ChatifyVectors.profile, width: 24, height: 24,
                      ),
                    ),
                  ),
                ),
                if (widget.isMenuExpanded) ...[
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      S.of(context).profile,
                      style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

