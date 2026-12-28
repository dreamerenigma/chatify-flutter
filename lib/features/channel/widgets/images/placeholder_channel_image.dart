import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../api/apis.dart';
import '../../../../utils/constants/app_colors.dart';

class PlaceholderChannelImage extends StatefulWidget {
  final String image;
  final double size;
  final double iconSize;
  final Widget? placeholderIcon;

  const PlaceholderChannelImage({
    super.key,
    required this.image,
    this.size = 80,
    this.iconSize = 42,
    this.placeholderIcon,
  });

  @override
  State<PlaceholderChannelImage> createState() => _PlaceholderChannelImageState();
}

class _PlaceholderChannelImageState extends State<PlaceholderChannelImage> {
  Future<String?>? _imageUrlFuture;

  @override
  void initState() {
    super.initState();
    _loadImageUrl();
  }

  @override
  void didUpdateWidget(covariant PlaceholderChannelImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      _loadImageUrl();
    }
  }

  void _loadImageUrl() {
    final image = widget.image.trim();

    if (image.isEmpty) {
      _imageUrlFuture = Future.value(null);
      return;
    }

    _imageUrlFuture = APIs.getMediaUrl(image);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.image.trim().isEmpty) {
      return _buildPlaceholder();
    }

    return FutureBuilder<String?>(
      future: _imageUrlFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoading();
        }

        final imageUrl = snapshot.data;

        if (imageUrl == null || imageUrl.isEmpty) {
          return _buildPlaceholder();
        }

        return CachedNetworkImage(
          width: widget.size,
          height: widget.size,
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          imageBuilder: (context, imageProvider) {
            return CircleAvatar(backgroundImage: imageProvider);
          },
          placeholder: (context, url) {
            return _buildLoading();
          },
          errorWidget: (context, url, error) {
            log('PlaceholderGroupImage ERROR: $error\nURL: $url');

            return _buildPlaceholder();
          },
        );
      },
    );
  }

  Widget _buildLoading() {
    return Shimmer.fromColors(
      baseColor: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey,
      highlightColor: context.isDarkMode ? ChatifyColors.lightSoftNight : ChatifyColors.grey,
      period: const Duration(milliseconds: 1500),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CircleAvatar(
          backgroundColor: ChatifyColors.buttonSecondary,
          child: Container(width: widget.size, height: widget.size, decoration: const BoxDecoration(color: ChatifyColors.white, shape: BoxShape.circle)),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CircleAvatar(
        backgroundColor: ChatifyColors.buttonSecondary,
        child: widget.placeholderIcon ?? Icon(Icons.group, size: widget.iconSize, color: ChatifyColors.grey),
      ),
    );
  }
}
