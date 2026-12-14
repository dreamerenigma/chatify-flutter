import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';

import '../../../utils/constants/app_colors.dart';

class BotImageViewerScreen extends StatefulWidget {
  final Widget image;
  final String title;
  final Color containerColor;
  final bool isVerified;
  final String? verifiedBadgeAsset;

  const BotImageViewerScreen({
    super.key,
    required this.image,
    required this.title,
    required this.containerColor,
    this.isVerified = false,
    this.verifiedBadgeAsset,
  });

  @override
  State<BotImageViewerScreen> createState() => _BotImageViewerScreenState();
}

class _BotImageViewerScreenState extends State<BotImageViewerScreen> {
  final GlobalKey _viewerKey = GlobalKey();
  final TransformationController _transformationController = TransformationController();
  bool _isZoomed = false;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _toggleZoom(TapDownDetails details) {
    final renderObject = _viewerKey.currentContext?.findRenderObject();

    if (renderObject is! RenderBox) return;

    final tapPosition = renderObject.globalToLocal(details.globalPosition);
    final scale = _isZoomed ? 1.0 : 2.0;
    final matrix = Matrix4.identity()..translateByDouble(tapPosition.dx * (1 - scale), tapPosition.dy * (1 - scale), 0.0, 1.0)..scaleByDouble(scale, scale, scale, 1.0);

    _transformationController.value = matrix;

    setState(() {
      _isZoomed = !_isZoomed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        elevation: 0,
        backgroundColor: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 25),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(widget.title, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400))),
            if (widget.isVerified && widget.verifiedBadgeAsset != null) ...[
              const SizedBox(width: 6),
              SvgPicture.asset(widget.verifiedBadgeAsset!, width: 18, height: 18, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
            ],
          ],
        ),
      ),
      body: InteractiveViewer(
        key: _viewerKey,
        transformationController: _transformationController,
        panEnabled: true,
        scaleEnabled: true,
        minScale: 1,
        maxScale: 4,
        child: GestureDetector(
          onTapDown: _toggleZoom,
          child: Center(
            child: AspectRatio(aspectRatio: 1, child: Container(width: double.infinity, color: widget.containerColor, alignment: Alignment.center, child: widget.image)),
          ),
        ),
      ),
    );
  }
}

