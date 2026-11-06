import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../api/apis.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../dialogs/sticker_info_bottom_sheet_dialog.dart';
import 'message_meta.dart';

class StickerMessage extends StatefulWidget {
  final String imageUrl;
  final dynamic message;
  final String packName;

  const StickerMessage({
    super.key,
    required this.imageUrl,
    required this.message,
    required this.packName,
  });

  @override
  State<StickerMessage> createState() => _StickerMessageState();
}

class _StickerMessageState extends State<StickerMessage> {
  String? stickerUrl;
  bool isLoading = true;

  String _getStickerPackName() {
    final parts = widget.message.msg.toString().split('/');

    if (parts.length < 3) return '';

    final packName = parts[parts.length - 2];

    return packName.replaceAll('_', ' ').replaceAll('-', ' ').split(RegExp(r'\s+')).where((word) => word.isNotEmpty).map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase()).join(' ');
  }

  @override
  void initState() {
    super.initState();
    _loadSticker();
  }

  Future<void> _loadSticker() async {
    try {
      final url = await APIs.getMediaUrl(widget.imageUrl);

      if (!mounted) return;

      setState(() {
        stickerUrl = url;
        isLoading = false;
      });
    } catch (e, st) {
      log('[STICKER] Failed to get URL: $e');
      log('$st');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading)
          SizedBox(width: 200, height: 200, child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3)))
        else if (stickerUrl != null && stickerUrl!.isNotEmpty)
          GestureDetector(
            onTap: () {
              showStickerInfoBottomSheetDialog(context, stickerUrl: stickerUrl!, packName: _getStickerPackName(), message: widget.message);
            },
            child: Image.network(
              stickerUrl!,
              width: 200,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                log('[STICKER] Image load failed: $error');

                return const SizedBox(width: 200, height: 200, child: Center(child: Icon(Icons.broken_image_outlined, size: 30)));
              },
            ),
          )
        else
          const SizedBox(width: 200, height: 200, child: Center(child: Icon(Icons.broken_image_outlined, size: 30))),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: widget.message.fromId == APIs.me.id
                ? (context.isDarkMode ? ChatifyColors.greenMessageBorderDark : ChatifyColors.greenMessageLight)
                : (context.isDarkMode ? ChatifyColors.popupColorDark : ChatifyColors.grey),
              borderRadius: BorderRadius.circular(25),
            ),
            child: MessageMeta(
              message: widget.message,
              isWebOrWindows: Platform.isWindows,
              showCheck: widget.message.fromId == APIs.me.id,
              isSender: false,
              fitContent: true,
            ),
          ),
        ),
      ],
    );
  }
}
