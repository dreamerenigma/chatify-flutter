import 'dart:convert';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:http/http.dart' as http;
import '../../../../utils/constants/app_links.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class StickerPackTile extends StatefulWidget {
  final String packId;
  final String name;
  final String? previewUrl;
  final String stickerCount;
  final bool isAdded;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const StickerPackTile({
    super.key,
    required this.packId,
    required this.name,
    required this.previewUrl,
    required this.stickerCount,
    required this.isAdded,
    required this.onToggle,
    required this.onTap,
  });

  @override
  State<StickerPackTile> createState() => _StickerPackTileState();
}

class _StickerPackTileState extends State<StickerPackTile> {
  List<String> _previewUrls = [];
  bool _loadingPreviews = true;

  @override
  void initState() {
    super.initState();
    _loadPreviews();
  }

  @override
  void didUpdateWidget(covariant StickerPackTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.packId != widget.packId) {
      _loadPreviews();
    }
  }

  Future<void> _loadPreviews() async {
    setState(() => _loadingPreviews = true);

    try {
      final response = await http.get(Uri.parse('${AppLinks.baseUrl}/api/stickers/packs/${widget.packId}'));

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      final data = decoded is Map ? decoded['data'] : null;
      final stickers = data is Map ? data['stickers'] : null;
      final urls = <String>[];

      if (stickers is List) {
        for (final item in stickers) {
          if (item is Map && item['url'] is String) {
            final url = (item['url'] as String).trim();
            if (url.isNotEmpty) urls.add(url);
          }

          if (urls.length == 5) break;
        }
      }

      if (!mounted) return;

      setState(() {
        _previewUrls = urls;
        _loadingPreviews = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _previewUrls = widget.previewUrl != null ? [widget.previewUrl!] : [];
        _loadingPreviews = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 4),
                        Text(
                          'Яндекс Диск · ${widget.stickerCount} стикеров',
                          style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: Row(
                  children: [
                    Expanded(
                      child: _loadingPreviews
                        ? Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)),
                                strokeWidth: 3,
                              ),
                            ),
                          )
                        : _previewUrls.isEmpty
                          ? const Align(alignment: Alignment.centerLeft, child: Icon(Icons.broken_image_outlined, size: 25))
                          : Row(
                              children: [
                                for (var i = 0; i < _previewUrls.length; i++)
                                  Padding(
                                    padding: EdgeInsets.only(right: i == _previewUrls.length - 1 ? 0 : 4),
                                    child: SizedBox(
                                      width: 42,
                                      height: 42,
                                      child: Image.network(_previewUrls[i], fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, size: 25)),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      tooltip: widget.isAdded ? 'Убрать из ваших стикеров' : 'Добавить набор',
                      onPressed: widget.onToggle,
                      icon: Icon(widget.isAdded ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded, size: 25),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
