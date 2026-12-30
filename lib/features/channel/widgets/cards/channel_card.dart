import 'dart:developer';
import 'package:chatify/api/apis.dart';
import 'package:chatify/common/widgets/animations/scale_on_tap.dart';
import 'package:chatify/core/enums/message_type.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/platforms/platform_utils.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../models/channel_model.dart';

class ChannelCard extends StatefulWidget {
  final ChannelModel channel;
  final VoidCallback? onTap;
  final VoidCallback? onSubscribe;
  final bool isSubscribed;
  final String? currentUserId;

  const ChannelCard({
    super.key,
    required this.channel,
    this.onTap,
    this.onSubscribe,
    this.isSubscribed = true,
    this.currentUserId,
  });

  @override
  State<ChannelCard> createState() => _ChannelCardState();
}

class _ChannelCardState extends State<ChannelCard> {
  String? _imageUrl;
  bool _isLoadingImage = false;

  String _formatMessageTime(DateTime date) {
    return TimeOfDay.fromDateTime(date).format(context);
  }

  @override
  void initState() {
    super.initState();
    _loadChannelImage();
  }

  @override
  void didUpdateWidget(covariant ChannelCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.channel.image != widget.channel.image) {
      _loadChannelImage();
    }
  }

  Future<void> _loadChannelImage() async {
    final imagePath = widget.channel.image.trim();

    if (imagePath.isEmpty) {
      setState(() {
        _imageUrl = null;
        _isLoadingImage = false;
      });
      return;
    }

    setState(() => _isLoadingImage = true);

    try {
      final url = await APIs.mediaService.getUrl(imagePath);

      if (!mounted) return;

      setState(() {
        _imageUrl = url;
        _isLoadingImage = false;
      });
    } catch (e) {
      log('Channel image loading error: $e');

      if (!mounted) return;

      setState(() {
        _imageUrl = null;
        _isLoadingImage = false;
      });
    }
  }

  String _formatSubscribers(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1).replaceAll('.', ',')}М';
    }

    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll('.', ',')}К';
    }

    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(left: isWindows ? 16 : 8, right: isWindows ? 15 : 8, bottom: 6),
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightBackground,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              _buildChannelAvatar(context),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.channel.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                ),
                              ),
                              if (widget.channel.isVerified && widget.channel.subscribersCount >= 1000) ...[
                                const SizedBox(width: 5),
                                SvgPicture.asset(ChatifyVectors.starburstCheck, width: 17, height: 17, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn), fit: BoxFit.contain),
                              ],
                            ],
                          ),
                        ),
                        if (widget.channel.lastMessage != null && (widget.isSubscribed || widget.channel.ownerId == widget.currentUserId)) ...[
                          const SizedBox(width: 8),
                          Text(
                            _formatMessageTime(widget.channel.lastMessage!.sent.toDate()),
                            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 13, fontWeight: FontWeight.w400),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    if (widget.channel.lastMessage != null && (widget.isSubscribed || widget.channel.ownerId == widget.currentUserId))
                      _buildLastMessagePreview(context)
                    else if (widget.channel.ownerId == widget.currentUserId)
                      Text(
                        'Создан канал \'${widget.channel.name}\'',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      )
                    else if (widget.isSubscribed)
                      _buildLastMessagePreview(context)
                    else
                      Text(
                        'Подписчики ${_formatSubscribers(widget.channel.subscribersCount)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      ),
                  ],
                ),
              ),
              if (widget.onSubscribe != null) ...[
                const SizedBox(width: 8),
                ScaleOnTap(
                  onTap: () {
                    widget.onSubscribe;
                  },
                  scaleFactor: 0.97,
                  child: OutlinedButton(
                    onPressed: widget.onSubscribe,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      splashFactory: NoSplash.splashFactory,
                      backgroundColor: widget.isSubscribed ? ChatifyColors.transparent : colorsController.getColor(colorsController.selectedColorScheme.value),
                      foregroundColor: ChatifyColors.black.withValues(alpha: 0.15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      side: widget.isSubscribed ? BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey, width: 1) : BorderSide.none,
                    ),
                    child: Text(
                      widget.isSubscribed ? 'Подписан' : 'Подписаться',
                      style: TextStyle(color: widget.isSubscribed ? (context.isDarkMode ? ChatifyColors.blue : ChatifyColors.black) : ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChannelAvatar(BuildContext context) {
    final fallback = Center(
      child: SvgPicture.asset(
        ChatifyVectors.channel,
        width: 25,
        height: 25,
        fit: BoxFit.contain,
        colorFilter: const ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn),
      ),
    );

    return CircleAvatar(
      radius: 25,
      backgroundColor: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.grey,
      child: ClipOval(
        child: SizedBox(
          width: 50,
          height: 50,
          child: _isLoadingImage
            ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),)
            : _imageUrl != null
              ? Image.network(
                  _imageUrl!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return fallback;
                  },
                )
              : fallback,
        ),
      ),
    );
  }

  Widget _buildLastMessagePreview(BuildContext context) {
    final message = widget.channel.lastMessage;

    if (message == null) {
      return Text(
        'Нет сообщений',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
      );
    }

    final isImage = message.type == MessageType.image || message.type == MessageType.gif;
    final isVideo = message.type == MessageType.video;
    final mediaLabel = isImage ? 'Картинка' : isVideo ? 'Видео' : null;
    final caption = message.caption?.trim();
    final previewText = caption != null && caption.isNotEmpty ? caption : mediaLabel ?? message.msg;

    return Row(
      children: [
        const Icon(Icons.check_rounded, size: 18, color: ChatifyColors.darkGrey),
        const SizedBox(width: 4),
        if (mediaLabel != null) ...[
          Icon(isVideo ? Icons.videocam_outlined : Icons.image_rounded, size: 17, color: ChatifyColors.darkGrey),
          const SizedBox(width: 5),
        ],
        Expanded(
          child: Text(
            previewText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
          ),
        ),
      ],
    );
  }
}
