import 'package:chatify/api/apis.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import 'package:material_ui/material_ui.dart';

class ChannelAppBar extends StatelessWidget implements PreferredSizeWidget {
  final ChannelModel channel;
  final bool isPublic;
  final VoidCallback? onLinkPressed;
  final VoidCallback? onMorePressed;
  final VoidCallback? onTitlePressed;

  const ChannelAppBar({
    super.key,
    required this.channel,
    required this.isPublic,
    this.onLinkPressed,
    this.onMorePressed,
    this.onTitlePressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Future<String?> _getChannelImageUrl() async {
    if (channel.image.trim().isEmpty) return null;

    return APIs.mediaService.getUrl(channel.image);
  }

  Widget _buildChannelImage(BuildContext context) {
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
      radius: 21,
      backgroundColor: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.grey,
      child: ClipOval(
        child: FutureBuilder<String?>(
          future: _getChannelImageUrl(),
          builder: (context, snapshot) {
            final imageUrl = snapshot.data;

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(width: 42, height: 42, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
            }

            if (imageUrl == null || imageUrl.isEmpty) {
              return fallback;
            }

            return Image.network(imageUrl, width: 42, height: 42, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => fallback);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      titleSpacing: -5,
      backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
      leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded, size: 25)),
      title: Material(
        color: ChatifyColors.transparent,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          borderRadius: BorderRadius.circular(8),
          splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          onTap: onTitlePressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                _buildChannelImage(context),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                      const SizedBox(height: 3),
                      Text(
                        isPublic ? 'Публичный канал' : 'Приватный канал',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: onLinkPressed,
          icon: const Icon(Icons.link, size: 25),
        ),
        IconButton(
          onPressed: onMorePressed,
          icon: const Icon(Icons.more_vert_rounded, size: 25),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
