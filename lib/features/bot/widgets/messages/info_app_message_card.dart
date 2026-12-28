import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/features/chat/widgets/messages/message_meta.dart';
import 'package:chatify/features/chat/widgets/widget/media_widget.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class InfoAppMessageCard extends StatelessWidget {
  final MessageModel message;
  final VoidCallback? onInternalAction;

  const InfoAppMessageCard({
    super.key,
    required this.message,
    this.onInternalAction,
  });

  Future<void> _handleAction(BuildContext context) async {
    final card = message.infoCard;

    if (card == null) return;

    switch (card.actionType) {
      case 'url':
        final value = card.actionValue;

        if (value == null || value.isEmpty) return;

        final uri = Uri.tryParse(value);

        if (uri == null) return;

        await launchUrl(uri, mode: LaunchMode.externalApplication);
        break;
      case 'internal':
        onInternalAction?.call();
        break;
      case 'none':
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = message.infoCard;

    if (card == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, top: 2),
          child: Row(
            children: [
              Text('Chatify', style: TextStyle(color: ChatifyColors.switcherPrimary, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
              const SizedBox(width: 4),
              SvgPicture.asset(ChatifyVectors.starburstCheck, width: 16, height: 16, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: MediaWidget(
            message: message,
            isSender: false,
            isDownloading: false,
            isUploading: false,
            isUploadFailed: false,
            onDownload: () {},
            imageUrls: [message.msg],
            mediaPaths: message.mediaPaths,
            mediaWidth: double.infinity,
            mediaHeight: 230,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            card.title,
            style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w600, height: 1.3),
          ),
        ),
        const SizedBox(height: 6),
        if (card.description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              card.description,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 17, fontWeight: FontWeight.w400, height: 1.4),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 4),
          child: Align(alignment: Alignment.centerRight, child: MessageMeta(message: message, isWebOrWindows: false, showCheck: false, isSender: true)),
        ),
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0, color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey),
        if (card.buttonText.isNotEmpty)
          Center(
            child: TextButton(
              onPressed: card.actionType == 'none' ? null : () => _handleAction(context),
              style: TextButton.styleFrom(
                splashFactory: NoSplash.splashFactory,
                overlayColor: ChatifyColors.transparent,
                foregroundColor: ChatifyColors.transparent,
                backgroundColor: ChatifyColors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              ),
              child: Text(card.buttonText, style: TextStyle(color: ChatifyColors.primary, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w500)),
            ),
          ),
      ],
    );
  }
}
