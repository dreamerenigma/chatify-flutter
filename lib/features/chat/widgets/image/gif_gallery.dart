import 'dart:convert';
import 'dart:developer';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;
import '../../../../config/config.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class GifGallery extends StatefulWidget {
  final ValueChanged<String>? onGifTap;

  const GifGallery({
    super.key,
    this.onGifTap,
  });

  @override
  State<GifGallery> createState() => _GifGalleryState();
}

class _GifGalleryState extends State<GifGallery> {
  List<Map<String, dynamic>> _gifs = [];
  bool _isLoading = true;
  String? _error;

  final List<Map<String, String>> _gifCategories = [
    {'emoji': '👋', 'title': 'Привет!'},
    {'emoji': '😂', 'title': 'Ха-ха'},
    {'emoji': '❤️', 'title': 'Любовь'},
    {'emoji': '😥', 'title': 'Грусть'},
    {'emoji': '😮', 'title': 'Ух ты!'},
    {'emoji': '🥳', 'title': 'Ура!'},
    {'emoji': '👍', 'title': 'Да'},
  ];

  @override
  void initState() {
    super.initState();
    _loadGifs();
  }

  Future<void> _loadGifs() async {
    try {
      final uri = Uri.https(
        'api.giphy.com',
        '/v1/gifs/trending',
        {
          'api_key': Config.giphyKey,
          'limit': '30',
          'rating': 'g',
          'bundle': 'messaging_non_clips',
        },
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('GIPHY: HTTP ${response.statusCode}');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final data = json['data'] as List<dynamic>;

      final gifs = data.whereType<Map<String, dynamic>>().where((gif) {
        final images = gif['images'] as Map<String, dynamic>?;

        return images?['fixed_width']?['url'] != null || images?['downsized']?['url'] != null;
      }).toList();

      if (!mounted) return;

      setState(() {
        _gifs = gifs;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = 'Не удалось загрузить GIF';
      });

      log('GIF loading error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.white;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: Container(
        color: backgroundColor,
        child: Column(
          children: [
            Expanded(child: _buildGallery(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildGallery(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),
        _buildGifCategories(context),
        const SizedBox(height: 10),
        Expanded(
          child: _isLoading
            ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3))
            : _error != null
              ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _error = null;
                        });

                        _loadGifs();
                      },
                      child: Text('Повторить', style: TextStyle(fontSize: ChatifySizes.borderRadiusMd, fontWeight: FontWeight.w400)),
                    ),
                  ],
                ),
              )
            : _gifs.isEmpty
              ? Center(child: Text('GIF не найдены', style: TextStyle(fontSize: ChatifySizes.borderRadiusMd, fontWeight: FontWeight.w400)))
              : MasonryGridView.count(
                  padding: const EdgeInsets.only(left: 4, right: 4, bottom: 4),
                  crossAxisCount: 3,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  itemCount: _gifs.length,
                  itemBuilder: (context, index) {
                    final images = _gifs[index]['images']
                    as Map<String, dynamic>;

                    final rendition = images['fixed_width'] ?? images['downsized'];
                    final url = rendition['url'] as String;
                    final aspectRatio = switch (index % 4) {0 => 0.85, 1 => 1.15, 2 => 0.72, _ => 1.0};

                    return GestureDetector(
                      onTap: () => widget.onGifTap?.call(url),
                      child: ClipRRect(
                        child: AspectRatio(
                          aspectRatio: aspectRatio,
                          child: Image.network(
                            url,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;

                              return Container(
                                color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.lightGrey,
                                alignment: Alignment.center,
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.lightGrey,
                                alignment: Alignment.center,
                                child: const Icon(Icons.gif, size: 27),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGifCategories(BuildContext context) {
    final borderColor = context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.lightGrey;

    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: [
          ..._gifCategories.map((category) {
            return Container(
              margin: const EdgeInsets.only(right: 7),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: ChatifyColors.darkBackground, border: Border.all(color: borderColor, width: 1), borderRadius: BorderRadius.circular(35)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(category['emoji']!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                  const SizedBox(width: 6),
                  Text(category['title']!, style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black, fontSize: 13, fontWeight: FontWeight.w400)),
                ],
              ),
            );
          }),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: ChatifyColors.darkBackground, border: Border.all(color: borderColor, width: 1), borderRadius: BorderRadius.circular(35)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search, size: 18, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black),
                const SizedBox(width: 6),
                Text('Найти ещё', style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black, fontSize: 13, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
