import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:chatify/core/enums/snack_bar_position_type.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/channel/screens/qr_code_channel_screen.dart';
import 'package:chatify/features/group/widgets/images/placeholder_group_image.dart';
import 'package:chatify/features/personalization/screens/send/send_file_screen.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:chatify/utils/popups/dialogs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class ChannelLinkScreen extends StatefulWidget {
  final ChannelModel channel;

  const ChannelLinkScreen({
    super.key,
    required this.channel,
  });

  @override
  State<ChannelLinkScreen> createState() => _ChannelLinkScreenState();
}

class _ChannelLinkScreenState extends State<ChannelLinkScreen> {
  String get _channelLink => 'https://chatify.ru/channel/${widget.channel.id}/';

  Future<void> _copyChannelLink() async {
    await Clipboard.setData(ClipboardData(text: _channelLink));

    CustomIconSnackBar.showAnimatedSnackBar(
      context,
      'Ссылка скопированна!',
      icon: const Icon(BootstrapIcons.check_circle),
      iconColor: ChatifyColors.success,
      position: SnackBarPositionType.bottom,
      offset: 20,
    );

    if (!mounted) return;
  }

  Future<void> _shareChannelLink() async {
    await SharePlus.instance.share(ShareParams(text: 'Follow the ${widget.channel.name} channel on Chatify: $_channelLink', title: widget.channel.name));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: Column(
            children: [
              AppBar(
                title: Text('Ссылка на канал', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
                titleSpacing: 0,
                backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 25),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 8),
              child: Text(
                'Пользователи, перешедшие по этой ссылке, могут просматривать и подписываться на этот канал.',
                style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.4),
              ),
            ),
            Material(
              color: ChatifyColors.transparent,
              child: InkWell(
                mouseCursor: SystemMouseCursors.basic,
                splashFactory: NoSplash.splashFactory,
                splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      ClipOval(child: SizedBox(width: 65, height: 65, child: PlaceholderGroupImage(image: widget.channel.image, size: 65))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.channel.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 3),
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: _channelLink));
                              },
                              child: Text(
                                _channelLink,
                                style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: 15, fontWeight: FontWeight.w400),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 15, bottom: 5),
            Column(
              children: [
                _buildChannelLinkOption(
                  icon: SvgPicture.asset(ChatifyVectors.arrowBendDoubleUpRight, width: 23, height: 23, colorFilter: const ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                  title: 'Отправить ссылку через Chatify',
                  onTap: () {
                    Navigator.push(context, createPageRoute(SendFileScreen(linkToSend: _channelLink, fileToSend: '', allowPop: true)));
                  },
                ),
                _buildChannelLinkOption(
                  icon: SvgPicture.asset(ChatifyVectors.statusAdd, width: 27, height: 27, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                  title: 'Поделиться в моем статусе',
                  onTap: _shareChannelLink,
                ),
                _buildChannelLinkOption(
                  icon: SvgPicture.asset(ChatifyVectors.copy, width: 23, height: 23, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                  title: 'Скопировать ссылку',
                  onTap: _copyChannelLink,
                ),
                _buildChannelLinkOption(
                  icon: const Icon(Icons.share_outlined, size: 23, color: ChatifyColors.darkGrey),
                  title: 'Поделиться ссылкой',
                  onTap: () async {
                    final text = 'Подписывайтесь на ${widget.channel.name} канал в Chatify: ''https://chatify.ru/p.ru/channel/${widget.channel.id}';

                    await SharePlus.instance.share(ShareParams(text: text, title: widget.channel.name));
                  },
                ),
                _buildChannelLinkOption(
                  icon: const Icon(Icons.qr_code, size: 23, color: ChatifyColors.darkGrey),
                  title: 'QR код',
                  onTap: () {
                    Navigator.push(context, createPageRoute(QrCodeChannelScreen(channel: widget.channel)));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelLinkOption({required Widget icon, required String title, required VoidCallback onTap}) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
          child: Row(
            children: [
              SizedBox(width: 27, height: 27, child: icon),
              const SizedBox(width: 25),
              Expanded(child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400))),
            ],
          ),
        ),
      ),
    );
  }
}
