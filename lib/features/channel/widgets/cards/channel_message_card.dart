import 'package:chatify/api/channel_api.dart';
import 'package:chatify/core/enums/message_type.dart';
import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../utils/constants/app_colors.dart';

class ChannelMessageCard extends StatefulWidget {
  final MessageModel message;
  final int viewsCount;
  final ValueChanged<MessageModel>? onForward;

  const ChannelMessageCard({
    super.key,
    required this.message,
    this.viewsCount = 0,
    this.onForward,
  });

  @override
  State<ChannelMessageCard> createState() => _ChannelMessageCardState();
}

class _ChannelMessageCardState extends State<ChannelMessageCard> {
  Future<String?>? _imageUrlFuture;

  bool get _isImage => widget.message.type == MessageType.image || widget.message.type == MessageType.gif;

  String _formatTime(BuildContext context) {
    final date = widget.message.sent.toDate();

    return TimeOfDay.fromDateTime(date).format(context);
  }

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  void _loadImage() {
    final message = widget.message;

    if (message.type == MessageType.image || message.type == MessageType.gif) {
      _imageUrlFuture = ChannelApi.mediaService.getUrl(message.msg);
    }
  }

  @override
  void didUpdateWidget(covariant ChannelMessageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.msg != widget.message.msg) {
      _loadImage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white;
    final textColor = context.isDarkMode ? ChatifyColors.grey : ChatifyColors.black;

    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Card(
            elevation: 0,
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            color: backgroundColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isImage)
                    _buildImage(context)
                  else
                    _buildTextMessage(textColor),
                ],
              ),
            ),
          ),
          if (widget.onForward != null)
            Positioned(left: 16, bottom: -18, child: _buildForwardButton()),
        ],
      ),
    );
  }

  Widget _buildTextMessage(Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 4, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(widget.message.msg, style: TextStyle(color: textColor, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4)),
          Align(alignment: Alignment.centerRight, child: _buildImageInfo(context)),
        ],
      ),
    );
  }

  Widget _buildForwardButton() {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        onTap: () => widget.onForward?.call(widget.message),
        borderRadius: BorderRadius.circular(25),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha(35), blurRadius: 5, offset: const Offset(0, 2))],
          ),
          child: SvgPicture.asset(
            ChatifyVectors.arrowBendDoubleUpRight,
            width: 21,
            height: 21,
            colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.grey : ChatifyColors.darkerGrey, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 280,
      child: FutureBuilder<String?>(
        future: _imageUrlFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildImagePlaceholder();
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildImagePlaceholder(child: const Icon(Icons.broken_image_outlined, size: 25, color: ChatifyColors.grey));
          }

          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  snapshot.data!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return _buildImagePlaceholder();
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return _buildImagePlaceholder(child: const Icon(Icons.broken_image_outlined, size: 25, color: ChatifyColors.grey));
                  },
                ),
                Positioned(right: 7, bottom: 2, child: _buildImageInfo(context)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageInfo(BuildContext context) {
    final infoColor = ChatifyColors.grey.withValues(alpha: 0.8);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.visibility, size: 15, color: infoColor),
        const SizedBox(width: 5),
        Text(widget.viewsCount.toString(), style: TextStyle(color: infoColor, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400)),
        const SizedBox(width: 4),
        Text('·', style: TextStyle(color: infoColor, fontSize: 15)),
        const SizedBox(width: 4),
        Text(_formatTime(context), style: TextStyle(color: infoColor, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400)),
        const SizedBox(width: 5),
        Icon(Icons.check_rounded, size: 16, color: infoColor),
      ],
    );
  }

  Widget _buildImagePlaceholder({Widget? child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: ChatifyColors.black,
        alignment: Alignment.center,
        child: child ?? CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
      ),
    );
  }
}
