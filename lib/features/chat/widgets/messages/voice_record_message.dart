import 'dart:developer';
import 'dart:io';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatify/api/chat_api.dart';
import 'package:chatify/core/enums/message_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import 'package:just_audio/just_audio.dart';
import '../../../../api/apis.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';
import '../painters/voice_waveform_painter.dart';

class VoiceRecordMessage extends StatefulWidget {
  final MessageModel message;
  final UserModel user;
  final bool isSender;

  const VoiceRecordMessage({
    super.key,
    required this.message,
    required this.user,
    required this.isSender,
  });

  @override
  State<VoiceRecordMessage> createState() => _VoiceRecordMessageState();
}

class _VoiceRecordMessageState extends State<VoiceRecordMessage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final List<double> _amplitudes = [];
  bool _isPlaying = false;
  bool isLoadingProfileImage = false;
  bool _isWaveformLoading = false;
  String? _profileImageUrl;
  double _progress = 0.0;
  double _playbackSpeed = 1.0;
  Duration _currentPosition = Duration.zero;

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Duration get _messageDuration {
    return Duration(milliseconds: widget.message.audioDuration ?? 0);
  }

  Duration get _displayDuration {
    return _isPlaying || _currentPosition > Duration.zero ? _currentPosition : _messageDuration;
  }

  /// -- Получаем ID диалога.
  String _getConversationId() {
    final otherUserId = widget.message.fromId == APIs.user.uid ? widget.message.toId : widget.message.fromId;

    return ChatApi.getConversationId(otherUserId);
  }

  @override
  void initState() {
    super.initState();
    _audioPlayer.positionStream.listen((position) {
      if (!mounted) return;

      final playerDuration = _audioPlayer.duration;
      final totalDuration = playerDuration ?? Duration(seconds: widget.message.audioDuration ?? 0);

      setState(() {
        _currentPosition = position;

        if (totalDuration.inMilliseconds > 0) {
          _progress = (position.inMilliseconds / totalDuration.inMilliseconds).clamp(0.0, 1.0);
        }
      });
    });
    _audioPlayer.durationStream.listen((duration) {
      log('Audio duration: $duration');
    });
    _audioPlayer.playerStateStream.listen((state) async {
      if (!mounted) return;

      if (state.processingState == ProcessingState.completed) {
        await _audioPlayer.pause();
        await _audioPlayer.seek(Duration.zero);

        if (!mounted) return;

        setState(() {
          _isPlaying = false;
          _progress = 0.0;
          _currentPosition = Duration.zero;
        });

        return;
      }

      final isPlaying = state.playing && state.processingState != ProcessingState.completed;

      if (_isPlaying != isPlaying) {
        setState(() {
          _isPlaying = isPlaying;
        });
      }
    });
    _loadProfileImage();
    _restoreWaveform();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  /// -- Скачиваем голосовое сообщение во временный файл.
  Future<File> _downloadVoiceFile(String url) async {
    final client = HttpClient();

    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Voice download failed: ${response.statusCode}',
        );
      }

      final directory = await Directory.systemTemp.createTemp('chatify_voice_');

      final file = File('${directory.path}/voice.m4a');

      await response.pipe(file.openWrite());

      if (!await file.exists() || await file.length() == 0) {
        throw Exception('Downloaded voice file is empty');
      }

      return file;
    } finally {
      client.close();
    }
  }

  /// -- Извлекаем waveform из аудиофайла.
  Future<List<double>> _extractWaveform(String localPath) async {
    final controller = WaveformExtractionController();

    try {
      final amplitudes = await controller.extractWaveformData(path: localPath, noOfSamples: 40);

      return amplitudes.map((value) => value.clamp(0.0, 1.0).toDouble()).toList();
    } catch (e, stackTrace) {
      log('WAVEFORM EXTRACTION ERROR: $e', stackTrace: stackTrace);
      return const [];
    }
  }

  /// -- Восстанавливаем waveform для старого голосового сообщения.
  Future<void> _restoreWaveform() async {
    if (_isWaveformLoading || widget.message.type != MessageType.voice || widget.message.waveform.isNotEmpty) {
      return;
    }

    _isWaveformLoading = true;

    File? temporaryFile;

    try {
      final conversationId = _getConversationId();

      final messageRef = APIs.firestore.collection('Chats').doc(conversationId).collection('messages').doc(widget.message.id);
      final snapshot = await messageRef.get();

      if (!snapshot.exists) return;

      final existingWaveform = snapshot.data()?['waveform'];

      if (existingWaveform is List && existingWaveform.isNotEmpty) {
        if (!mounted) return;

        setState(() {
          _amplitudes..clear()..addAll(existingWaveform.whereType<num>().map((value) => value.toDouble()));
        });

        return;
      }

      final url = await APIs.mediaService.getUrl(widget.message.msg);

      if (url == null || url.isEmpty) {
        throw Exception('Failed to get voice download URL');
      }

      temporaryFile = await _downloadVoiceFile(url);

      final waveform = await _extractWaveform(temporaryFile.path);

      if (waveform.isEmpty) {
        log('Waveform restoration skipped: empty result');
        return;
      }

      await APIs.firestore.runTransaction((transaction) async {
        final currentSnapshot = await transaction.get(messageRef);

        if (!currentSnapshot.exists) return;

        final currentWaveform = currentSnapshot.data()?['waveform'];

        if (currentWaveform is List && currentWaveform.isNotEmpty) {
          return;
        }

        transaction.update(messageRef, { 'waveform': waveform });
      });

      if (!mounted) return;

      setState(() {
        _amplitudes..clear()..addAll(waveform);
      });

      log('Waveform successfully restored: ${widget.message.id}');
    } catch (e, stackTrace) {
      log('WAVEFORM RESTORATION ERROR: $e', stackTrace: stackTrace);
    } finally {
      if (temporaryFile != null) {
        try {
          final directory = temporaryFile.parent;

          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        } catch (e) {
          log('TEMP VOICE FILE CLEANUP ERROR: $e');
        }
      }

      _isWaveformLoading = false;
    }
  }

  Future<void> _togglePlayback() async {
    try {
      if (_audioPlayer.playing) {
        await _audioPlayer.pause();
        return;
      }

      if (_audioPlayer.processingState == ProcessingState.ready) {
        await _audioPlayer.setSpeed(_playbackSpeed);
        await _audioPlayer.play();
        return;
      }

      final yandexPath = widget.message.msg;
      final url = await APIs.mediaService.getUrl(yandexPath);

      if (url == null || url.isEmpty) {
        throw Exception('Failed to get Yandex Disk download URL');
      }

      await _audioPlayer.setUrl(url);
      await _audioPlayer.setSpeed(_playbackSpeed);

      await _audioPlayer.play();
    } catch (e, stackTrace) {
      log('VOICE PLAYBACK ERROR: $e', stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isPlaying = false;
      });
    }
  }

  Future<void> _changePlaybackSpeed() async {
    final newSpeed = switch (_playbackSpeed) {
      1.0 => 1.5, 1.5 => 2.0, _ => 1.0
    };

    setState(() {
      _playbackSpeed = newSpeed;
    });

    await _audioPlayer.setSpeed(newSpeed);
  }

  Future<void> _loadProfileImage() async {
    final imagePath = widget.user.image.trim();

    if (imagePath.isEmpty) {
      return;
    }

    if (mounted) {
      setState(() {
        isLoadingProfileImage = true;
      });
    }

    try {
      final url = await APIs.getMediaUrl(imagePath);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = url;
        isLoadingProfileImage = false;
      });

    } catch (e, stackTrace) {
      log('PROFILE IMAGE URL ERROR: $e', stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = null;
        isLoadingProfileImage = false;
      });
    }
  }

  void _updateWaveformProgress(double localX) {
    final renderBox = context.findRenderObject() as RenderBox;
    const markerRadius = 7.0;

    final minX = markerRadius;
    final maxX = renderBox.size.width - markerRadius;

    if (maxX <= minX) return;

    final progress = ((localX - minX) / (maxX - minX)).clamp(0.0, 1.0);

    setState(() {
      _progress = progress;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        textDirection: widget.isSender ? TextDirection.rtl : TextDirection.ltr,
        children: [
          GestureDetector(
            onTap: _changePlaybackSpeed,
            child: SizedBox(
              width: 60,
              height: 50,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      ...previousChildren,
                      ?currentChild,
                    ],
                  );
                },
                child: _isPlaying
                  ? Container(
                      key: const ValueKey('speed'),
                      width: 60,
                      height: 33,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.black.withValues(alpha: 0.25) : ChatifyColors.grey, borderRadius: BorderRadius.circular(30)),
                      child: Text(
                        '${_playbackSpeed % 1 == 0 ? _playbackSpeed.toInt() : _playbackSpeed}x',
                        style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w600),
                      ),
                    )
                  : SizedBox(
                      key: const ValueKey('avatar'),
                      width: 50,
                      height: 50,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Align(
                            alignment: widget.isSender ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(shape: BoxShape.circle,),
                              clipBehavior: Clip.antiAlias,
                              child: Image.network(
                                _profileImageUrl ?? '',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) {
                                  return Container(color: ChatifyColors.grey, child: SvgPicture.asset(ChatifyVectors.profile, width: 50, height: 50));
                                },
                              ),
                            ),
                          ),
                          Positioned(
                            left: widget.isSender ? -6 : null,
                            right: widget.isSender ? null : -6,
                            bottom: -2,
                            child: SvgPicture.asset(ChatifyVectors.microphoneFilled, width: 21, height: 21),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(onTap: _togglePlayback,child: SvgPicture.asset(_isPlaying ? ChatifyVectors.pauseFilled : ChatifyVectors.playFilled, width: 27, height: 27, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn))),
                    const SizedBox(width: 8),
                    Expanded(child: _buildWaveform()),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 38),
                  child: Text(
                    _formatDuration(_displayDuration),
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.buttonDisabled : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400, height: 1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) => _updateWaveformProgress(details.localPosition.dx),
      onPanStart: (details) => _updateWaveformProgress(details.localPosition.dx),
      onPanUpdate: (details) => _updateWaveformProgress(details.localPosition.dx),
      child: SizedBox(
        width: double.infinity,
        height: 30,
        child: CustomPaint(
          painter: VoiceWaveformPainter(
            progress: _progress,
            color: context.isDarkMode ? ChatifyColors.darkGrey.withValues(alpha: 0.5) : ChatifyColors.grey,
            activeColor: ChatifyColors.darkGrey,
            markerColor: ChatifyColors.lightBlueLink,
            amplitudes: _amplitudes.isNotEmpty ? _amplitudes : widget.message.waveform,
          ),
        ),
      ),
    );
  }
}
