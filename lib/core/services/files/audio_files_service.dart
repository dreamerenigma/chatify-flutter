import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../../features/chat/models/audio_track_model.dart';

class AudioFilesService {
  static const MethodChannel _channel = MethodChannel('chatify/audio_files');

  Future<bool> requestPermission() async {
    if (kIsWeb || !Platform.isAndroid) {
      return false;
    }

    try {
      final result = await _channel.invokeMethod<bool>('requestAudioPermission');

      return result ?? false;
    } on PlatformException catch (e) {
      log('Audio permission error: ${e.message}');
      return false;
    }
  }

  Future<List<AudioTrackModel>> getAudioFiles() async {
    if (kIsWeb || !Platform.isAndroid) {
      throw UnsupportedError('Платформа не поддерживается');
    }

    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getAudioFiles');

      if (result == null) {
        return [];
      }

      final tracks = result.map((item) {
        final data = Map<String, dynamic>.from(item as Map);

        return AudioTrackModel(
          id: (data['id'] as num).toInt(),
          path: data['uri'] as String,
          title: (data['title'] as String?)?.trim().isNotEmpty == true ? data['title'] as String : data['displayName'] as String? ?? 'Unknown',
          artist: data['artist'] as String?,
          duration: Duration(milliseconds: (data['duration'] as num?)?.toInt() ?? 0),
          size: (data['size'] as num?)?.toInt() ?? 0,
        );
      }).toList();

      tracks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

      return tracks;
    } on PlatformException catch (e) {
      debugPrint('Get audio files error: ${e.message}');
      rethrow;
    }
  }
}

class AudioPermissionException implements Exception {
  const AudioPermissionException();

  @override
  String toString() => 'Нет разрешения на чтение аудиофайлов';
}
