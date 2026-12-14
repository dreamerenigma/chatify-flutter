import 'dart:async';
import 'package:getxify/getxify.dart';
import 'package:just_audio/just_audio.dart';
import '../models/audio_track_model.dart';

class AudioPlayerController extends GetxController {
  final AudioPlayer _player = AudioPlayer();
  final RxnInt currentTrackId = RxnInt(null);
  final RxBool isPlaying = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isPaused = false.obs;
  final RxDouble progress = 0.0.obs;
  Duration? _duration;

  @override
  void onInit() {
    super.onInit();
    _player.positionStream.listen((position) {
      final duration = _duration;

      if (duration == null || duration.inMilliseconds == 0) {
        progress.value = 0;
        return;
      }

      progress.value = (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
    });

    _player.durationStream.listen((duration) {
      _duration = duration;
    });

    _player.playerStateStream.listen((state) {
      isPlaying.value = state.playing;

      if (state.processingState == ProcessingState.completed) {
        currentTrackId.value = null;
        isPlaying.value = false;
        isPaused.value = false;
        isLoading.value = false;
        progress.value = 0;
        _duration = null;
      }
    });
  }

  Future<void> toggleTrack(AudioTrackModel track) async {
    if (currentTrackId.value == track.id) {
      if (isPlaying.value) {
        await pause();
      } else {
        await resume();
      }

      return;
    }

    await play(track);
  }

  Future<void> play(AudioTrackModel track) async {
    try {
      isLoading.value = true;
      isPaused.value = false;
      progress.value = 0;
      currentTrackId.value = track.id;

      await _player.setAudioSource(AudioSource.uri(Uri.parse(track.path)));

      _duration = _player.duration;
      isLoading.value = false;

      unawaited(_startPlayback());
    } catch (e) {
      isLoading.value = false;
      isPlaying.value = false;
      isPaused.value = false;
      currentTrackId.value = null;

      Get.log('Audio playback error: $e');
    }
  }

  Future<void> _startPlayback() async {
    try {
      await _player.play();
    } catch (e) {
      isPlaying.value = false;
      isPaused.value = false;
      Get.log('Audio playback error: $e');
    }
  }

  Future<void> pause() async {
    await _player.pause();

    isPlaying.value = false;
    isPaused.value = true;
  }

  Future<void> resume() async {
    isPaused.value = false;
    unawaited(_startPlayback());
  }

  @override
  void onClose() {
    _player.dispose();
    super.onClose();
  }
}

