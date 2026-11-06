import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../controllers/audio_player_controller.dart';
import '../../models/audio_track_model.dart';
import '../painters/gradient_circle_border_painter.dart';

class AudioFileTile extends StatefulWidget {
  final AudioTrackModel track;
  final VoidCallback? onTap;

  const AudioFileTile({
    super.key,
    required this.track,
    this.onTap,
  });

  @override
  State<AudioFileTile> createState() => _AudioFileTileState();
}

class _AudioFileTileState extends State<AudioFileTile> {
  final audioController = Get.find<AudioPlayerController>();

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }

    return '${duration.inMinutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes Б';

    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1).replaceAll('.', ',')} КБ';
    }

    final mb = kb / 1024;
    if (mb < 1024) {
      return '${mb.toStringAsFixed(1).replaceAll('.', ',')} МБ';
    }

    final gb = mb / 1024;
    return '${gb.toStringAsFixed(1).replaceAll('.', ',')} ГБ';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: ChatifyColors.amber, shape: BoxShape.rectangle, borderRadius: BorderRadius.circular(4)),
                child: Icon(Icons.headphones_outlined, size: 30, color: ChatifyColors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Text(
                        widget.track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: _formatDuration(widget.track.duration), style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                          TextSpan(text: '  ·  ', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400)),
                          TextSpan(text: _formatFileSize(widget.track.size), style: TextStyle(color: ChatifyColors.ascentRed, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
              Obx(() {
                final isCurrentTrack = audioController.currentTrackId.value == widget.track.id;
                final isPlaying = isCurrentTrack && audioController.isPlaying.value;
                final isPaused = isCurrentTrack && audioController.isPaused.value;
                final isLoading = isCurrentTrack && audioController.isLoading.value;
                final progress = isCurrentTrack ? audioController.progress.value : 0.0;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => audioController.toggleTrack(widget.track),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isCurrentTrack)
                          SizedBox(
                            width: 36,
                            height: 36,
                            child: CircularProgressIndicator(
                              value: isLoading ? null : progress,
                              strokeWidth: 1.5,
                              backgroundColor: ChatifyColors.grey.withAlpha(35),
                              valueColor: AlwaysStoppedAnimation<Color>(isPaused ? ChatifyColors.amber : ChatifyColors.ascentRed),
                            ),
                          )
                        else
                          Positioned.fill(
                            child: CustomPaint(
                              painter: GradientCircleBorderPainter(
                                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xBF424242), Color(0xBF232323), Color(0x19000000)]),
                                strokeWidth: 1,
                              ),
                            ),
                          ),

                        Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: ChatifyColors.grey.withAlpha(25)),
                          child: Center(
                            child: isLoading
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.5))
                              : Icon(isPlaying ? Icons.pause_outlined : Icons.play_arrow_outlined, size: 16, color: isPaused ? ChatifyColors.amber : ChatifyColors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
