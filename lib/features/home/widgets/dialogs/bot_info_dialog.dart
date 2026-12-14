import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../api/apis.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../bot/models/bot_model.dart';
import '../../../bot/models/info_app_model.dart';
import '../../../bot/models/support_model.dart';
import '../../../bot/screens/bot_chat_screen.dart';
import '../../../bot/screens/bot_image_viewer_screen.dart';
import '../../../bot/screens/bot_info_screen.dart';
import '../../../bot/screens/info_app_info_screen.dart';
import '../../../bot/screens/support_chat_screen.dart';
import '../../../bot/screens/support_info_screen.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class BotInfoDialog extends StatefulWidget {
  final SupportAppModel? support;
  final InfoAppModel? infoApp;
  final BotModel? bot;
  final bool isInfoApp;
  final String title;
  final String imageAsset;
  final Color containerColor;

  const BotInfoDialog({
    super.key,
    this.support,
    this.infoApp,
    this.bot,
    this.isInfoApp = false,
    required this.title,
    required this.imageAsset,
    required this.containerColor,
  });

  @override
  State<BotInfoDialog> createState() => _BotInfoDialogState();
}

class _BotInfoDialogState extends State<BotInfoDialog> {
  @override
  Widget build(BuildContext context) {
    final name = widget.support != null
      ? '${widget.support!.name} ${widget.support!.surname}'
        : widget.bot != null
          ? widget.bot!.name
          : widget.infoApp?.name ?? '';

    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * .6,
        height: MediaQuery.of(context).size.height * .35,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  GestureDetector(
                    onTap: () {
                      final Widget viewer;

                      if (widget.bot != null) {
                        viewer = BotImageViewerScreen(
                          image: widget.bot!.avatar != null && widget.bot!.avatar!.isNotEmpty
                            ? Image.network(widget.bot!.avatar!, width: 250, height: 250, fit: BoxFit.contain)
                            : SvgPicture.asset(ChatifyVectors.masterBot, width: 250, height: 250, colorFilter: const ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn),
                          ),
                          title: widget.bot!.name,
                          containerColor: widget.containerColor,
                          isVerified: widget.bot!.isVerified,
                          verifiedBadgeAsset: ChatifyVectors.starburstCheck,
                        );
                      } else {
                        viewer = BotImageViewerScreen(
                          image: SvgPicture.asset(widget.imageAsset, width: 250, height: 250, colorFilter: const ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                          title: name,
                          containerColor: widget.containerColor,
                        );
                      }

                      Navigator.pop(context);
                      Navigator.push(context, createPageRoute(viewer));
                    },
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(color: widget.containerColor),
                        child: Padding(
                          padding: const EdgeInsets.all(50),
                          child: SvgPicture.asset(widget.imageAsset, width: double.infinity, height: double.infinity, colorFilter: ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn)),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ChatifyColors.black.withAlpha((0.3 * 255).toInt()),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      padding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.width * .01, horizontal: MediaQuery.of(context).size.width * .05),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              style: TextStyle(color: ChatifyColors.white, fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.bot?.isVerified == true) ...[
                            const SizedBox(width: 5),
                            SvgPicture.asset(ChatifyVectors.starburstCheck, width: 18, height: 18, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 35),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () {
                          if (widget.bot != null) {
                            Navigator.push(context, createPageRoute(BotChatScreen(bot: widget.bot!, user: APIs.me)));
                          } else if (widget.isInfoApp) {
                            Navigator.push(context, createPageRoute(SupportChatScreen(support: widget.support)));
                          }
                        },
                        icon: widget.isInfoApp
                          ? Icon(Icons.search_rounded, size: 27, color: colorsController.getColor(colorsController.selectedColorScheme.value))
                          : SvgPicture.asset(
                              ChatifyVectors.messageOutline,
                              width: 30,
                              height: 30,
                              colorFilter: ColorFilter.mode(colorsController.getColor(colorsController.selectedColorScheme.value), BlendMode.srcIn),
                            ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () {
                          if (widget.support != null) {
                            Navigator.push(context, createPageRoute(SupportInfoScreen(support: widget.support!)));
                          } else if (widget.infoApp != null) {
                            Navigator.push(context, createPageRoute(InfoAppInfoScreen(infoApp: widget.infoApp!)));
                          } else if (widget.bot != null) {
                            Navigator.push(context, createPageRoute(BotInfoScreen(bot: widget.bot!)));
                          }
                        },
                        icon: Icon(Icons.info_outline_rounded, size: 27, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 35),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

