import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../utils/constants/app_colors.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/dividers/custom_divider.dart';
import '../controllers/audio_files_controller.dart';
import '../widgets/tiles/audio_file_tile.dart';

class SendAudioScreen extends StatelessWidget {
  const SendAudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioFilesController controller = Get.find<AudioFilesController>();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            title: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Отправить аудио', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                SizedBox(height: 2),
                Text('Нажмите, чтобы выбрать', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400)),
              ],
            ),
            titleSpacing: 0,
            elevation: 0,
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            actions: [
              IconButton(icon: Icon(Icons.search, size: 25), onPressed: () {}),
            ],
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3);
        }

        if (controller.isPermissionDenied.value) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Для просмотра аудиозаписей ''необходимо разрешение', textAlign: TextAlign.center, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.retryPermission,
                  child: Text('Повторить', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ),
              ],
            ),
          );
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(child: Text(controller.errorMessage.value, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)));
        }

        if (controller.audioTracks.isEmpty) {
          return Center(child: Text('Аудиозаписи не найдены', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)));
        }

        return ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: ListView.separated(
            itemCount: controller.audioTracks.length,
            itemBuilder: (context, index) {
              final track = controller.audioTracks[index];

              return AudioFileTile(track: track, onTap: () {});
            },
            separatorBuilder: (context, index) {
              return CustomDivider(indent: 82, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0);
            },
          ),
        );
      }),
    );
  }
}
