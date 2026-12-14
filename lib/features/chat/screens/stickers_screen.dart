import 'dart:convert';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import 'package:http/http.dart' as http;
import '../../../utils/constants/app_links.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../widgets/tiles/sticker_pack_tile.dart';

class StickersScreen extends StatefulWidget {
  const StickersScreen({super.key});

  @override
  State<StickersScreen> createState() => _StickersScreenState();
}

class _StickersScreenState extends State<StickersScreen> {
  final Set<String> _addedPackIds = {};
  int _selectedTab = 0;
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _packs = [];

  @override
  void initState() {
    super.initState();
    _loadStickerPacks();
  }

  Future<void> _loadStickerPacks() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(Uri.parse('${AppLinks.baseUrl}/api/stickers/packs'));

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
        throw const FormatException('Некорректный ответ сервера');
      }

      final packs = (decoded['data'] as List).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();

      if (!mounted) return;

      setState(() {
        _packs = packs;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Не удалось загрузить наборы стикеров';
        _isLoading = false;
      });
    }
  }

  void _togglePack(String packId) {
    setState(() {
      if (!_addedPackIds.add(packId)) {
        _addedPackIds.remove(packId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final visiblePacks = _selectedTab == 0 ? _packs : _packs.where((pack) => _addedPackIds.contains(pack['id'])).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        elevation: 0,
        title: Text('Стикеры', style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          Row(
            children: [
              _buildTab('Все стикеры', 0),
              _buildTab('Ваши стикеры', 1),
            ],
          ),
          Expanded(
            child: _isLoading ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3)) : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      const SizedBox(height: 12),
                      TextButton(onPressed: _loadStickerPacks, child: Text('Повторить', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
                    ],
                  ),
                )
              : visiblePacks.isEmpty
                  ? Center(child: Text(_selectedTab == 0 ? 'Наборы стикеров пока отсутствуют' : 'Вы ещё не добавили наборы', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)))
                  : RefreshIndicator(
                      color: colorsController.getColor(colorsController.selectedColorScheme.value),
                      onRefresh: _loadStickerPacks,
                      child: ScrollConfiguration(
                        behavior: NoGlowScrollBehavior(),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: visiblePacks.length,
                          itemBuilder: (context, index) {
                            final pack = visiblePacks[index];
                            final packId = pack['id']?.toString() ?? '';
                            final packName = pack['name']?.toString() ?? packId;
                            final previewUrl = pack['previewUrl']?.toString();
                            final count = pack['stickerCount']?.toString() ?? '0';
                            final isAdded = _addedPackIds.contains(packId);

                            return StickerPackTile(
                              key: ValueKey(packId),
                              packId: packId,
                              name: packName,
                              previewUrl: previewUrl,
                              stickerCount: count,
                              isAdded: isAdded,
                              onToggle: () => _togglePack(packId),
                              onTap: () {},
                            );
                          },
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: () => setState(() => _selectedTab = index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 48,
              child: Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? (context.isDarkMode ? ChatifyColors.white : ChatifyColors.black) : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400
                  ),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 2,
              width: double.infinity,
              color: isSelected ? colorsController.getColor(colorsController.selectedColorScheme.value) : ChatifyColors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

