import 'dart:io';
import 'package:chatify/features/chat/screens/send_audio_screen.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../domain/targets/chat_target.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../routes/custom_page_route.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../authentication/widgets/buttons/custom_radio_button.dart';
import '../../calls/widgets/popups/items/app_popup_menu_item.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../controllers/recent_files_controller.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../widgets/dialogs/edit_image_bottom_sheet_dialog.dart';
import '../widgets/tiles/files_settings_tile.dart';
import '../widgets/tiles/recent_file_tile.dart';

class FilesScreen extends StatefulWidget {
  final UserModel user;
  final ChatTarget chatTarget;
  final bool isUploading;
  final ValueChanged<bool> setUploading;
  final MessageModel? replyMessage;

  const FilesScreen({
    super.key,
    required this.user,
    required this.chatTarget,
    this.isUploading = false,
    required this.setUploading,
    this.replyMessage,
  });

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  final RecentFilesController controller = Get.find<RecentFilesController>();
  String selectedSort = 'date';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            title: Text(S.of(context).files, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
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
              IconButton(
                icon: Icon(Icons.search, size: 25),
                onPressed: () {},
              ),
              PopupMenuButton<int>(
                tooltip: S.of(context).more,
                position: PopupMenuPosition.under,
                offset: const Offset(-8, 0),
                menuPadding: EdgeInsets.symmetric(vertical: 4),
                constraints: const BoxConstraints(minWidth: 0, maxWidth: 160),
                icon: SvgPicture.asset(
                  ChatifyVectors.sort,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, BlendMode.srcIn),
                ),
                color: context.isDarkMode ? ChatifyColors.darkSlate : ChatifyColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.lightGrey;
                    }
                    return ChatifyColors.transparent;
                  }),
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  overlayColor: WidgetStateProperty.all(ChatifyColors.softNight.withAlpha((0.1 * 255).toInt())),
                ),
                onSelected: (value) {
                  setState(() {
                    selectedSort = value == 1 ? 'name' : 'date';
                  });

                  if (value == 1) {

                  } else if (value == 2) {

                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem<int>(
                    value: 1,
                    padding: EdgeInsets.zero,
                    child: AppPopupMenuItem(
                      text: 'Сортировка по имени',
                      trailing: CustomRadioButton(
                        title: '',
                        imagePath: '',
                        value: 'name',
                        groupValue: selectedSort,
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                  PopupMenuItem<int>(
                    value: 2,
                    padding: EdgeInsets.zero,
                    child: AppPopupMenuItem(
                      text: 'Сортировка по дате',
                      trailing: CustomRadioButton(
                        title: '',
                        imagePath: '',
                        value: 'date',
                        groupValue: selectedSort,
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              FilesSettingsTile(
                icon: Icon(Icons.storage_rounded, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                title: 'Просмотреть документы',
                subtitle: 'Выбрать файлы размером до 5 ГБ',
                onTap: () async {
                  final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['bmp', 'pdf', 'doc', 'docx', 'odt', 'rtf', 'txt', 'xls', 'xlsx', 'ods', 'csv', 'ppt', 'pptx', 'odp', 'zip', 'rar', '7z', 'tar', 'gz', 'apk']);

                  if (result.isNotEmpty) {
                    widget.setUploading(true);

                    for (var file in result) {
                      if (file.path == null) continue;

                      final documentFile = File(file.path!);
                      await widget.chatTarget.sendDocument(documentFile, replyToMessageId: widget.replyMessage?.id);
                    }

                    widget.setUploading(false);
                  }

                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
              FilesSettingsTile(
                icon: Icon(Icons.collections_outlined, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                title: 'Выбрать из галереи',
                subtitle: 'Выбрать фото или видео в исходном качестве',
                onTap: () {
                  showEditBottomSheetDialog(
                    context,
                    chatTarget: widget.chatTarget,
                    user: widget.user,
                    isUploading: widget.isUploading,
                    setUploading: widget.setUploading,
                    showActionPanel: false,
                  );
                },
              ),
              const SizedBox(height: 8),
              FilesSettingsTile(
                icon: Icon(Icons.document_scanner_outlined, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                title: 'Сканировать документы',
                subtitle: 'Сделайте фото документы',
                onTap: () {},
              ),
              const SizedBox(height: 8),
              FilesSettingsTile(
                icon: Icon(Icons.headphones_rounded, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
                title: 'Поиск аудио',
                subtitle: 'Выберите аудио- или музыкальные файлы',
                onTap: () {
                  Navigator.push(context, createPageRoute(SendAudioScreen()));
                },
              ),
              CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Недавние', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                if (controller.isLoading.value) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
                  );
                }

                if (controller.errorMessage.isNotEmpty) {
                  return Center(child: Text(controller.errorMessage.value, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)));
                }

                if (controller.recentFiles.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text('Недавних файлов пока нет', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
                  );
                }

                return Column(
                  children: controller.recentFiles.map((file) {
                    return RecentFileTile(file: file);
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
