import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class AnimatedStickerTile extends StatefulWidget {
  final String url;

  const AnimatedStickerTile({
    super.key,
    required this.url,
  });

  @override
  State<AnimatedStickerTile> createState() => _AnimatedStickerTileState();
}

class _AnimatedStickerTileState extends State<AnimatedStickerTile> {
  late final VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))..initialize().then((_) {
      if (!mounted) return;
      _controller..setLooping(true)..play();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(width: _controller.value.size.width, height: _controller.value.size.height, child: VideoPlayer(_controller)),
    );
  }
}
