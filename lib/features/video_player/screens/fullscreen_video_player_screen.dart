import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:video_player/video_player.dart';
import '../../../api/apis.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/formatters/formatter.dart';
import '../../chat/models/message_model.dart';
import '../../chat/widgets/bars/image_app_bar.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';

class FullScreenVideoPlayerScreen extends StatefulWidget {
  final MessageModel message;
  final List<String> videoUrls;
  final int initialIndex;
  final Duration initialPosition;

  const FullScreenVideoPlayerScreen({
    super.key,
    required this.message,
    required this.videoUrls,
    required this.initialPosition,
    this.initialIndex = 0,
  });

  @override
  FullScreenVideoPlayerScreenState createState() => FullScreenVideoPlayerScreenState();
}

class FullScreenVideoPlayerScreenState extends State<FullScreenVideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isAppBarVisible = true;
  String? _videoError;
  Timer? _hideTimer;

  String _formatVideoDuration(int? seconds) {
    final duration = Duration(seconds: seconds!);
    final minutes = duration.inMinutes;
    final remindSeconds = duration.inSeconds % 60;

    return '$minutes:${remindSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _startHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    final controller = _controller;
    if (controller != null) {
      controller.removeListener(_videoListener);
      controller.dispose();
    }
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();

    _hideTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted || !_isPlaying) return;

      setState(() {
        _showControls = false;
        _isAppBarVisible = false;
      });
    });
  }

  void _resetHideTimer() {
    _hideTimer?.cancel();

    setState(() {
      _showControls = true;
      _isAppBarVisible = true;
    });

    if (_isPlaying) {
      _startHideTimer();
    }
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();

      if (!mounted) return;

      setState(() {
        _showControls = true;
        _isAppBarVisible = true;
      });

      _startHideTimer();
    }
  }

  void _videoListener() {
    final controller = _controller;

    if (!mounted || controller == null || !controller.value.isInitialized) {
      return;
    }

    final isPlaying = controller.value.isPlaying;
    final position = controller.value.position;
    final duration = controller.value.duration;

    final wasPlaying = _isPlaying;
    final isFinished = duration > Duration.zero && position >= duration;

    setState(() {
      _isPlaying = isPlaying;

      if (!isPlaying || isFinished) {
        _showControls = true;
        _isAppBarVisible = true;
      }
    });

    if (!isPlaying || isFinished) {
      _hideTimer?.cancel();
      return;
    }

    if (!wasPlaying && isPlaying) {
      _startHideTimer();
    }
  }

  Future<void> _initializeVideo() async {
    final index = widget.initialIndex;

    if (widget.videoUrls.isEmpty || index < 0 || index >= widget.videoUrls.length) {
      if (mounted) {
        setState(() => _videoError = 'Некорректный адрес видео');
      }
      return;
    }

    VideoPlayerController? controller;

    try {
      final videoPath = widget.videoUrls[index];
      final videoUrl = await APIs.getMediaUrl(videoPath);

      if (!mounted) return;

      if (videoUrl == null || videoUrl.isEmpty) {
        throw Exception('Не удалось получить URL видео');
      }

      log('VIDEO PATH: $videoPath');
      log('RESOLVED VIDEO URL: $videoUrl');

      final uri = Uri.tryParse(videoUrl);

      if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http') || uri.host.isEmpty) {
        throw FormatException('Некорректный URL видео: $videoUrl');
      }

      controller = VideoPlayerController.networkUrl(uri);
      _controller = controller;

      await controller.initialize();

      controller.addListener(_videoListener);

      if (!mounted) return;

      final duration = controller.value.duration;
      final requestedPosition = widget.initialPosition;
      final safePosition = requestedPosition < duration ? requestedPosition : Duration.zero;

      if (safePosition > Duration.zero) {
        await controller.seekTo(safePosition);
      }

      if (!mounted) return;

      await controller.play();

      if (!mounted) return;

      setState(() {
        _isPlaying = controller!.value.isPlaying;
        _videoError = null;
      });
    } catch (e, stackTrace) {
      log('Video initialization/playback error: $e', stackTrace: stackTrace);

      if (mounted) {
        setState(() {
          _videoError = 'Не удалось загрузить видео';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return GestureDetector(
      onTap: () {
        if (controller == null || !controller.value.isInitialized || _videoError != null) {
          return;
        }

        _resetHideTimer();
        _togglePlayback();
      },
      child: Scaffold(
        backgroundColor: ChatifyColors.black,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: AnimatedOpacity(
            opacity: _isAppBarVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(
              ignoring: !_isAppBarVisible,
              child: ImageAppBar(
                user: APIs.me,
                message: widget.message,
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: _videoError != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 40, color: ChatifyColors.white),
                        const SizedBox(height: 12),
                        Text(_videoError!, style: const TextStyle(color: ChatifyColors.white)),
                      ],
                    )
                  : controller == null || !controller.value.isInitialized
                    ? CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3)
                    : AspectRatio(aspectRatio: controller.value.aspectRatio, child: VideoPlayer(controller),
                ),
              ),
              if (!_isPlaying && _showControls)
              Center(
                child: GestureDetector(
                  onTap: () {
                    _togglePlayback();
                  },
                  child: Container(
                    decoration: BoxDecoration(shape: BoxShape.circle, color: ChatifyColors.black.withAlpha((0.5 * 255).toInt())),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.play_arrow_rounded, size: 50, color: ChatifyColors.white),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 60,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 250),
                  child: IgnorePointer(
                    ignoring: !_showControls,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: ChatifyColors.darkBackground),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(color: ChatifyColors.blackGrey, borderRadius: BorderRadius.circular(35)),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextSelectionTheme(
                                      data: TextSelectionThemeData(
                                        cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                        selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                                        selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                      ),
                                      child: TextField(
                                        style: TextStyle(color: ChatifyColors.white, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                        decoration: InputDecoration(
                                            isDense: true,
                                            hintText: 'Ответить',
                                            hintStyle: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            disabledBorder: InputBorder.none,
                                            errorBorder: InputBorder.none,
                                            focusedErrorBorder: InputBorder.none,
                                            contentPadding: EdgeInsets.only(left: 12, right: 6)
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SvgPicture.asset(ChatifyVectors.heartEmoji, width: 25, height: 25),
                                  const SizedBox(width: 12),
                                  SvgPicture.asset(ChatifyVectors.laughingEmoji, width: 28, height: 28),
                                  const SizedBox(width: 12),
                                  SvgPicture.asset(ChatifyVectors.emojiAdd, width: 27, height: 27, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.borderSecondary : ChatifyColors.black, BlendMode.srcIn)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Visibility(
                visible: _showControls,
                child: Column(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 75),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (controller != null && controller.value.isInitialized) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(Formatter.formatDuration(controller.value.position), style: TextStyle(color: ChatifyColors.white, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                ),
                                Expanded(
                                  child: VideoProgressIndicator(
                                    controller,
                                    allowScrubbing: true,
                                    colors: VideoProgressColors(playedColor: colorsController.getColor(colorsController.selectedColorScheme.value), backgroundColor: ChatifyColors.grey),
                                  ),
                                ),
                              ],
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  _formatVideoDuration(widget.message.videoDuration),
                                  style: TextStyle(color: ChatifyColors.white, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
