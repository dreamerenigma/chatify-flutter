import 'package:getxify/getxify.dart';
import '../../../core/services/files/recent_files_service.dart';
import '../models/recent_file_model.dart';

class RecentFilesController extends GetxController {
  final RecentFilesService _service;

  RecentFilesController({
    RecentFilesService? service,
  }) : _service = service ?? RecentFilesService();

  final RxList<RecentFileModel> recentFiles = <RecentFileModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  int get filesCount => recentFiles.length;
  bool get hasFiles => recentFiles.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    loadRecentFiles();
  }

  Future<void> loadRecentFiles() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final files = await _service.getRecentFiles();

      recentFiles.assignAll(files);
    } catch (e) {
      errorMessage.value = 'Не удалось загрузить файлы';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshFiles() async {
    await loadRecentFiles();
  }
}

