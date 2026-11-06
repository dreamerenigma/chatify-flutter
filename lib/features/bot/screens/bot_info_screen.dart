import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../api/apis.dart';
import '../../../core/enums/snack_bar_position_type.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../routes/custom_page_route.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/popups/dialogs.dart';
import '../../personalization/widgets/items/profile_settings_item.dart';
import '../../updates/widgets/options/action_option.dart';
import '../../utils/widgets/dividers/custom_divider.dart';
import '../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../models/bot_model.dart';
import '../widgets/dialogs/verified_badge_bottom_sheet_dialog.dart';
import '../widgets/widget/expandable_description_widget.dart';
import 'bot_chat_screen.dart';
import 'bot_image_viewer_screen.dart';

class BotInfoScreen extends StatefulWidget {
  final BotModel bot;

  const BotInfoScreen({
    super.key,
    required this.bot,
  });

  @override
  State<BotInfoScreen> createState() => _BotInfoScreenState();
}

class _BotInfoScreenState extends State<BotInfoScreen> {
  final ValueNotifier<double> _scrollOffset = ValueNotifier(0);
  final ScrollController _scrollController = ScrollController();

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
                              _buildInfoDetails(context),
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
      valueListenable: _scrollOffset,
      builder: (context, scrollOffset, child) {
        final double progress = ((scrollOffset - 80) / 70).clamp(0.0, 1.0);
        final double borderOpacity = ((progress - 0.9) / 0.1).clamp(0.0, 1.0);

        return Positioned(
          top: 25,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 54,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: progress,
                    child: Container(
                      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.lightGrey),
                      child: Row(
                        children: [
                          const SizedBox(width: 60),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                createPageRoute(
                                  BotImageViewerScreen(
                                    image: SvgPicture.asset(ChatifyVectors.appLogoLight, width: 250, height: 250, colorFilter: const ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                                    title: 'Chatify Support',
                                    containerColor: ChatifyColors.greenSlate,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(color: ChatifyColors.blue, shape: BoxShape.circle),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(ChatifyVectors.masterBot, width: 25, height: 25, colorFilter: const ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.bot.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                SvgPicture.asset(ChatifyVectors.starburstCheck, width: 14, height: 14, colorFilter: const ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 4,
                  top: 7,
                  child: IconButton(icon: Icon(Icons.arrow_back_rounded, size: 25, color: ChatifyColors.white), onPressed: () => Navigator.pop(context)),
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

  Widget _buildInfoDetails(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              createPageRoute(
                BotImageViewerScreen(
                  image: SvgPicture.asset(ChatifyVectors.appLogoLight, width: 250, height: 250, colorFilter: const ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                  title: 'MasterBot',
                  containerColor: ChatifyColors.blue,
                  verifiedBadgeAsset: ChatifyVectors.starburstCheck,
                ),
              ),
            );
          },
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(color: ChatifyColors.blue, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: SvgPicture.asset(ChatifyVectors.masterBot, width: 85, height: 85, colorFilter: ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () {
            showVerifiedBadgeBottomSheetDialog(context);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.bot.name,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400),
              ),
              const SizedBox(width: 5),
              SvgPicture.asset(ChatifyVectors.starburstCheck, width: 18, height: 18, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '@${widget.bot.username}',
                      style: TextStyle(color: ChatifyColors.lightBlueLink, fontSize: 15),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Clipboard.setData(ClipboardData(text: widget.bot.username));
                          CustomIconSnackBar.showAnimatedSnackBar(
                            context,
                            'Имя бота скопировано!',
                            icon: const Icon(BootstrapIcons.check_circle),
                            iconColor: ChatifyColors.success,
                            position: SnackBarPositionType.bottom,
                            offset: 20,
                          );
                        },
                    ),
                    TextSpan(
                      text: ' · Бот',
                      style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black, fontSize: 15),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: widget.bot.username));
                  CustomIconSnackBar.showAnimatedSnackBar(
                    context,
                    'Имя бота скопировано!',
                    icon: const Icon(BootstrapIcons.check_circle),
                    iconColor: ChatifyColors.success,
                    position: SnackBarPositionType.bottom,
                    offset: 20,
                  );
                },
                child: Icon(Icons.copy, size: 15, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ActionOption(
              svgAsset: ChatifyVectors.messageOutline,
              label: S.of(context).write,
              onTap: () {
                Navigator.push(context, createPageRoute(BotChatScreen(bot: widget.bot, user: APIs.me)));
              },
            ),
            SizedBox(width: MediaQuery.of(context).size.width * 0.03),
            ActionOption(
              icon: Icons.search,
              label: S.of(context).search,
              onTap: () {},
            ),
          ],
        ),
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 20, bottom: 10),
        _buildDescriptionItem(),
        SizedBox(height: 6),
        ProfileSettingsItem(
          icon: SvgPicture.asset(ChatifyVectors.earth, width: 23, height: 23, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
          title: 'https://chatify.ru/masterbot',
          isLink: true,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          onTap: () async {
            final uri = Uri.parse('https://chatify.ru/masterbot');

            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25,
            child: Center(child: SvgPicture.asset(ChatifyVectors.shop, width: 22, height: 22, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn))),
          ),
          const SizedBox(width: 25),
          Expanded(
            child: ExpandableDescriptionWidget(
              text: 'MasterBot — ваш персональный помощник в Chatify. Он поможет разобраться в возможностях приложения, подскажет, как пользоваться функциями, и ответит на вопросы о работе сервиса. Откройте для себя Chatify с новой стороны вместе с MasterBot — вашим проводником в мире общения, удобства и новых возможностей.',
              maxLines: 7,
            ),
          ),
        ],
      ),
    );
  }
}
