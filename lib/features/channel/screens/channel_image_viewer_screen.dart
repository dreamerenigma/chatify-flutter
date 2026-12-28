import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatify/core/services/images/photo_share_service.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/utils/widgets/dialogs/edit_image_bottom_dialog.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class ChannelImageViewerScreen extends StatefulWidget {
  final ChannelModel channel;
  final String? image;

  const ChannelImageViewerScreen({
    super.key,
    required this.channel,
    this.image,
  });

  @override
  State<ChannelImageViewerScreen> createState() => _ChannelImageViewerScreenState();
}

class _ChannelImageViewerScreenState extends State<ChannelImageViewerScreen> {
  TransformationController transformationController = TransformationController();
  TapDownDetails _doubleTapDetails = TapDownDetails();
  bool _isZoomed = false;

  void _handleDoubleTap() {
    if (_isZoomed) {
      setState(() {
        _isZoomed = false;
        transformationController.value = Matrix4.identity();
      });
      return;
    }

    final position = _doubleTapDetails.localPosition;

    const scale = 2.0;

    final matrix = Matrix4.identity()
      ..translateByDouble(position.dx, position.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-position.dx, -position.dy, 0, 1);

    setState(() {
      _isZoomed = true;
      transformationController.value = matrix;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: ChatifyColors.black,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.2 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            titleSpacing: 0,
            elevation: 0,
            backgroundColor: ChatifyColors.transparent,
            title: Text('Картинка канала', style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.mode_edit_outlined),
                onPressed: () {
                  showEditImageBottomDialog(
                    context,
                    title: 'Картинка канала',
                    onImageSelected: (String value) {},
                    onEmojiSelected: (Color color, String emoji) {},
                    onDeletePressed: () {},
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined, size: 25),
                onPressed: () {
                  PhotoShareService.shareImage(context: context, image: widget.image ?? '');
                },
              ),
            ],
          ),
        ),
      ),
      body: Container(
        color: ChatifyColors.black,
        child: Center(
          child: Builder(
            builder: (context) {
              final imageUrl = widget.image;
              final hasImage = imageUrl != null && imageUrl.isNotEmpty;

              return GestureDetector(
                onDoubleTapDown: (details) => _doubleTapDetails = details,
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  transformationController: transformationController,
                  minScale: 1,
                  maxScale: 4,
                  child: hasImage
                    ? CachedNetworkImage(imageUrl: imageUrl, fit: _isZoomed ? BoxFit.cover : BoxFit.contain, width: double.infinity, height: double.infinity)
                    : Text('Не картинки канала', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

