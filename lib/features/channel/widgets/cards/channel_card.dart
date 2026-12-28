import 'dart:developer';
import 'package:chatify/api/apis.dart';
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

      log('CHANNEL IMAGE PATH: $imagePath');
      log('CHANNEL IMAGE URL: $url');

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
                    Text(widget.channel.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 5),
                    Text(
                      widget.channel.ownerId == widget.currentUserId
                        ? 'Создан канал \'${widget.channel.name}\'' : widget.isSubscribed ? (widget.channel.lastMessage?.msg ?? 'Нет сообщений')
                        : 'Подписчики ${_formatSubscribers(widget.channel.subscribersCount)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
              if (!widget.isSubscribed && widget.onSubscribe != null) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: widget.onSubscribe,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide.none,
                    splashFactory: NoSplash.splashFactory,
                    backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text('Подписаться', style: TextStyle(color: ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w400)),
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
          child: _isLoadingImage ? Center(
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
            )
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
}
