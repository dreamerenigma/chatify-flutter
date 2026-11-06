import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../domain/targets/chat_target.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import '../../controllers/mini_app_controller.dart';
import '../../models/mini_apps_model.dart';

void showOpenAppsBottomSheetDialog({required BuildContext context, required ChatTarget chatTarget}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: ChatifyColors.transparent,
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.93,
        expand: false,
        builder: (context, scrollController) {
          return OpenAppsBottomSheetDialog(scrollController: scrollController, chatTarget: chatTarget);
        },
      );
    },
  );
}

class OpenAppsBottomSheetDialog extends StatefulWidget {
  final ScrollController scrollController;
  final ChatTarget chatTarget;

  const OpenAppsBottomSheetDialog({
    super.key,
    required this.scrollController,
    required this.chatTarget,
  });

  @override
  State<OpenAppsBottomSheetDialog> createState() => _OpenAppsBottomSheetDialogState();
}

class _OpenAppsBottomSheetDialogState extends State<OpenAppsBottomSheetDialog> {
  final TextEditingController _searchController = TextEditingController();
  late final MiniAppController _controller;
  String _searchQuery = '';

  final List<Map<String, dynamic>> _recentApps = [
    {'name': 'Калькулятор', 'icon': Icons.calculate_outlined},
    {'name': 'Музыка', 'icon': Icons.music_note_rounded},
    {'name': 'Игры', 'icon': Icons.sports_esports_rounded},
  ];

  final List<Map<String, dynamic>> _chatifyApps = [
    {'name': 'Калькулятор', 'icon': Icons.calculate_outlined},
    {'name': 'Календарь', 'icon': Icons.calendar_month_rounded},
    {'name': 'Заметки', 'icon': Icons.note_alt_outlined},
    {'name': 'Редактор фото', 'icon': Icons.image_outlined},
  ];

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Игры', 'icon': Icons.sports_esports_rounded},
    {'name': 'Музыка и аудио', 'icon': Icons.music_note_rounded},
    {'name': 'Покупки', 'icon': Icons.shopping_bag_outlined},
    {'name': 'Инструменты', 'icon': Icons.build_outlined},
  ];

  IconData _getAppIcon(String category) {
    switch (category.toLowerCase()) {
      case 'игры':
        return Icons.sports_esports_rounded;
      case 'музыка':
      case 'музыка и аудио':
        return Icons.music_note_rounded;
      case 'покупки':
        return Icons.shopping_bag_outlined;
      case 'инструменты':
        return Icons.build_outlined;
      case 'фото':
        return Icons.image_outlined;
      case 'продуктивность':
        return Icons.calendar_month_rounded;
      default:
        return Icons.apps_rounded;
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = Get.find<MiniAppController>();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _closeDialog() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(25))),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: ChatifyColors.lightSoftNight, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 14),
          SizedBox(
            height: 60,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text('Мини-приложения', textAlign: TextAlign.center, style: TextStyle(fontSize: ChatifySizes.fontSizeBg, fontWeight: FontWeight.w400)),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(onPressed: _closeDialog, tooltip: 'Закрыть', padding: EdgeInsets.zero, icon: const Icon(Icons.close_rounded, size: 25)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 12),
            child: TextSelectionTheme(
              data: TextSelectionThemeData(
                cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
              ),
              child: TextField(
                controller: _searchController,
                cursorWidth: 1,
                cursorHeight: 21,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim().toLowerCase();
                  });
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  filled: true,
                  hintText: 'Поиск',
                  fillColor: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.lightGrey,
                  hintStyle: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.close_rounded, size: 25),
                      )
                    : null,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(35), borderSide: BorderSide.none),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(35), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(35), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
              ),
            ),
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: ListView(
                controller: widget.scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  if (_searchQuery.isEmpty) ...[
                    _buildRecentApps(),
                    const SizedBox(height: 16),
                    CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10),
                    const SizedBox(height: 20),
                    _buildChatifyApps(),
                    const SizedBox(height: 20),
                    CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10),
                    const SizedBox(height: 20),
                    _buildCategories(),
                  ] else ...[

                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentApps() {
    if (_recentApps.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Недавние', style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400)),
        const SizedBox(height: 16),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _recentApps.length,
            separatorBuilder: (_, _) => const SizedBox(width: 20),
            itemBuilder: (context, index) {
              final app = _recentApps[index];

              return SizedBox(
                width: 65,
                child: InkWell(
                  onTap: () {},
                  child: Column(
                    children: [
                      Icon(app['icon'], size: 32),
                      const SizedBox(height: 8),
                      Text(app['name'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChatifyApps() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('От Chatify', style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _chatifyApps.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 16, crossAxisSpacing: 8, mainAxisExtent: 85),
          itemBuilder: (context, index) {
            final app = _chatifyApps[index];

            return InkWell(
              onTap: () {},
              child: Column(
                children: [
                  Icon(app['icon'], size: 30),
                  const SizedBox(height: 8),
                  Text(app['name'], textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400)),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Категории', style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400)),
        const SizedBox(height: 12),
        ..._categories.map((category) {
          return InkWell(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(category['icon'], size: 25),
                  const SizedBox(width: 16),
                  Expanded(child: Text(category['name'], style: const TextStyle(fontSize: 15))),
                  const Icon(Icons.chevron_right_rounded, size: 22),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAppsContent() {
    return Obx(() {
      final apps = _controller.filteredApps;
      final categories = _controller.categories;

      if (_controller.isLoading.value && apps.isEmpty) {
        return const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator()));
      }

      if (_controller.errorMessage.value.isNotEmpty && apps.isEmpty) {
        return Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(_controller.errorMessage.value)));
      }

      if (apps.isEmpty) {
        return const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Приложения не найдены')));
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCategoryFilters(categories),
          const SizedBox(height: 20),
          Text(_searchController.text.isEmpty ? 'Приложения' : 'Результаты поиска', style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400)),
          const SizedBox(height: 12),
          ...apps.map(_buildAppCard),
        ],
      );
    });
  }

  Widget _buildCategoryFilters(List<String> categories) {
    return Obx(() {
      return SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final selected = _controller.selectedCategory.value == category;

            return ChoiceChip(
              label: Text(category == 'all' ? 'Все' : category),
              selected: selected,
              onSelected: (_) {
                _controller.selectCategory(category);
              },
              showCheckmark: false,
            );
          },
        ),
      );
    });
  }

  Widget _buildAppCard(MiniAppsModel app) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.lightGrey, borderRadius: BorderRadius.circular(15)),
              child: Icon(_getAppIcon(app.category), size: 27, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(app.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
                      if (app.isFeatured) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Colors.amber,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (app.shortDescription?.isNotEmpty == true) ? app.shortDescription! : app.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, height: 1.3, color: ChatifyColors.steelGrey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: 23, color: ChatifyColors.steelGrey),
          ],
        ),
      ),
    );
  }
}
