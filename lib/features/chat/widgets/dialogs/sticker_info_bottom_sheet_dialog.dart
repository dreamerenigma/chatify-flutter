import 'package:chatify/features/chat/widgets/dialogs/sticker_pack_info_bottom_sheet_dialog.dart';
import 'package:chatify/features/chat/widgets/dialogs/tiles/sticker_action_tile.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import '../../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../../models/message_model.dart';

void showStickerInfoBottomSheetDialog(BuildContext context, {required MessageModel message, required String stickerUrl, required String packName}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))),
    builder: (_) => StickerInfoBottomSheet(message: message, stickerUrl: stickerUrl, packName: packName),
  );
}

class StickerInfoBottomSheet extends StatelessWidget {
  final MessageModel message;
  final String stickerUrl;
  final String packName;

  const StickerInfoBottomSheet({
    super.key,
    required this.message,
    required this.stickerUrl,
    required this.packName,
  });

  String get packId {
    final parts = message.msg.split('/');

    if (parts.length < 3 || parts[0] != 'stickers') {
      throw FormatException('Некорректный путь стикера: ${message.msg}');
    }

    return parts[1];
  }

  void _openStickerPack(BuildContext context) {
    final id = packId;

    Navigator.pop(context);

    showStickerPackInfoBottomSheetDialog(context, packName: id);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 7),
                Container(width: 36, height: 4, decoration: BoxDecoration(color: ChatifyColors.steelGrey, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, size: 25),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                Image.network(
                  stickerUrl,
                  width: 150,
                  height: 150,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(width: 140, height: 140, child: Icon(Icons.broken_image_outlined, size: 36));
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(packName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                    const SizedBox(width: 10),
                    Container(width: 3, height: 3, decoration: const BoxDecoration(color: ChatifyColors.steelGrey, shape: BoxShape.circle)),
                    const SizedBox(width: 10),
                    Text('Chatify', style: TextStyle(fontSize: 15, color: context.isDarkMode ? ChatifyColors.steelGrey : ChatifyColors.grey)),
                  ],
                ),
                const SizedBox(height: 15),
                CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 10),
                StickerActionTile(
                  svgAsset: ChatifyVectors.star,
                  iconSize: 23,
                  title: 'Добавить в избранное',
                  onTap: () => Navigator.pop(context),
                ),
                StickerActionTile(
                  svgAsset: ChatifyVectors.stickerAdd,
                  iconSize: 24,
                  title: 'Добавить в набор стикеров',
                  onTap: () => Navigator.pop(context),
                ),
                StickerActionTile(
                  icon: Icons.edit_outlined,
                  title: 'Изменить',
                  onTap: () => Navigator.pop(context),
                ),
                StickerActionTile(
                  svgAsset: ChatifyVectors.apps,
                  iconSize: 23,
                  title: 'Просмотреть набор стикеров',
                  onTap: () => _openStickerPack(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
