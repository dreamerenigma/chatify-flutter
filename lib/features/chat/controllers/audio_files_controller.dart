import 'package:getxify/getxify.dart';
import '../../../core/services/files/audio_files_service.dart';
import '../models/audio_track_model.dart';

class AudioFilesController extends GetxController {
  final AudioFilesService _service;

  AudioFilesController({
    AudioFilesService? service,
  }) : _service = service ?? AudioFilesService();

  final RxList<AudioTrackModel> audioTracks = <AudioTrackModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasPermission = false.obs;
  final RxBool isPermissionDenied = false.obs;
  final RxString errorMessage = ''.obs;

  bool _isRequesting = false;

  @override
  void onInit() {
    super.onInit();
    loadAudioFiles();
  }

  /// -- Загружает аудиозаписи.
  Future<void> loadAudioFiles() async {
    if (_isRequesting) return;

    _isRequesting = true;
    isLoading.value = true;
    errorMessage.value = '';
    isPermissionDenied.value = false;

    try {
      final permission = await _service.requestPermission();

      hasPermission.value = permission;

      if (!permission) {
        isPermissionDenied.value = true;
        audioTracks.clear();
        return;
      }

      final tracks = await _service.getAudioFiles();
      audioTracks.assignAll(tracks);

      audioTracks.assignAll(tracks);
    } on AudioPermissionException {
      hasPermission.value = false;
      isPermissionDenied.value = true;
      audioTracks.clear();
    } catch (e) {
      errorMessage.value = 'Не удалось загрузить аудиозаписи';
    } finally {
      isLoading.value = false;
      _isRequesting = false;
    }
  }

  /// -- Обновляет список аудиозаписей.
  Future<void> refreshAudioFiles() async {
    await loadAudioFiles();
  }

  /// -- Повторный запрос разрешения.
  Future<void> retryPermission() async {
    await loadAudioFiles();
  }

  int get audioCount => audioTracks.length;

  bool get hasAudio => audioTracks.isNotEmpty;
}

