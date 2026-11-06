import 'dart:convert';
import 'dart:developer';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:http/http.dart' as http;
import '../../../../core/enums/custom_scale_button_type.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_links.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../../utils/widgets/buttons/custom_scale_button.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import '../../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../tiles/animated_sticker_tile.dart';

void showStickerPackInfoBottomSheetDialog(BuildContext context, {required String packName}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))),
    builder: (_) {
      return FractionallySizedBox(heightFactor: 0.85, child: StickerPackInfoBottomSheet(packName: packName));
    },
  );
}

class StickerPackInfoBottomSheet extends StatefulWidget {
  final String packName;

  const StickerPackInfoBottomSheet({
    super.key,
    required this.packName,
  });

  @override
  State<StickerPackInfoBottomSheet> createState() => _StickerPackInfoBottomSheetState();
}

class _StickerPackInfoBottomSheetState extends State<StickerPackInfoBottomSheet> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _pack;
  List<Map<String, dynamic>> _stickers = [];

  String formatPackSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  void initState() {
    super.initState();
    _loadStickerPacks();
  }

  Future<void> _loadStickerPacks() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final uri = Uri.parse('${AppLinks.baseUrl}/api/stickers/packs/${Uri.encodeComponent(widget.packName)}');

      log('BASE URL: ${AppLinks.baseUrl}');
      log('REQUEST URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Cache-Control': 'no-cache, no-store, max-age=0',
          'Pragma': 'no-cache',
        },
      );

      log('STATUS CODE: ${response.statusCode}');
      log('RESPONSE HEADERS: ${response.headers}');

      log('Sticker pack status: ${response.statusCode}');
      log('Sticker pack response: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      final packData = decoded['data'];

      log('PACK NAME: ${packData['name']}');
      log('PACK DESCRIPTION: ${packData['description']}');

      if (decoded is! Map<String, dynamic> || decoded['success'] != true || decoded['data'] is! Map<String, dynamic>) {
        throw const FormatException('Некорректный ответ сервера');
      }

      final pack = Map<String, dynamic>.from(decoded['data']);

      if (pack['stickers'] is! List) {
        throw const FormatException('Список стикеров отсутствует');
      }

      final stickers = (pack['stickers'] as List).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();

      if (!mounted) return;

      setState(() {
        _pack = pack;
        _stickers = stickers;
        _isLoading = false;
      });

      log('Sticker count: ${stickers.length}');
    } catch (e, stackTrace) {
      log('Failed to load sticker pack', error: e, stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _error = 'Не удалось загрузить стикеры';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    _buildStickerGrid(),
                    _buildPackInfo(),
                  ],
                ),
              ),
            ),
          ),
          buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const SizedBox(height: 7),
        Container(width: 36, height: 4, decoration: BoxDecoration(color: ChatifyColors.steelGrey, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.asset(
                ChatifyVectors.arrowBendDoubleUpRight,
                width: 25,
                height: 25,
                colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, BlendMode.srcIn),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_pack?['name']?.toString() ?? widget.packName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400, height: 1.4)),
                    const Text('Нажмите, чтобы отправить стикер', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.close_rounded, size: 25), onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 15, bottom: 10),
      ],
    );
  }

  Widget _buildStickerGrid() {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.all(30),
        child: Center(
          child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
        ),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(_error!, textAlign: TextAlign.center, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _loadStickerPacks,
              child: Text('Повторить', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
            ),
          ],
        ),
      );
    }

    if (_stickers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text('В этом наборе пока нет стикеров', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1),
      itemCount: _stickers.length,
      itemBuilder: (context, index) {
        final sticker = _stickers[index];
        final format = sticker['format']?.toString().toLowerCase();

        if (format == 'webm') {
          return AnimatedStickerTile(url: sticker['url']?.toString() ?? '');
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            sticker['url']?.toString() ?? '',
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;

              return Center(
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 2)),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return const Center(child: Icon(Icons.broken_image_outlined));
            },
          ),
        );
      },
    );
  }

  Widget _buildPackInfo() {
    if (_pack == null) {
      return const SizedBox.shrink();
    }

    final stickerCount = _pack!['stickerCount'] ?? _stickers.length;
    final totalSize = (_pack!['totalSize'] as num?)?.toInt() ?? 0;
    final description = (_pack!['description'] ?? '').toString().trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Chatify', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black)),
              const SizedBox(width: 6),
              const Text('·', style: TextStyle(color: ChatifyColors.steelGrey)),
              const SizedBox(width: 6),
              Text(formatPackSize(totalSize), style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.steelGrey)),
              const SizedBox(width: 6),
              const Text('·', style: TextStyle(color: ChatifyColors.steelGrey)),
              const SizedBox(width: 6),
              Text('$stickerCount стикеров', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.steelGrey)),
            ],
          ),

          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(description, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, height: 1.4, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black)),
          ],
        ],
      ),
    );
  }

  Widget buildBottomButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 15, bottom: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CustomScaleButton(
            type: CustomScaleButtonType.filled,
            onPressed: () {},
            label: Text('Добавить в стикеры', style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
