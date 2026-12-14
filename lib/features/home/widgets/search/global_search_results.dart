import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../core/enums/global_search_result_type.dart';
import '../../models/global_search_result_model.dart';

class GlobalSearchResults extends StatelessWidget {
  final String query;
  final List<GlobalSearchResultModel> results;
  final ValueChanged<GlobalSearchResultModel>? onResultTap;

  const GlobalSearchResults({
    super.key,
    required this.query,
    required this.results,
    this.onResultTap,
  });

  String _getTitle(GlobalSearchResultType type) {
    switch (type) {
      case GlobalSearchResultType.user:
        return 'КОНТАКТЫ';
      case GlobalSearchResultType.group:
        return 'ГРУППЫ';
      case GlobalSearchResultType.channel:
        return 'КАНАЛЫ';
      case GlobalSearchResultType.bot:
        return 'БОТЫ';
      case GlobalSearchResultType.community:
        return 'СООБЩЕСТВА';
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupedResults = <GlobalSearchResultType, List<GlobalSearchResultModel>>{};

    for (final result in results) {
      groupedResults.putIfAbsent(result.type, () => []).add(result);
    }

    if (query.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(ChatifyVectors.search, width: 40, height: 40, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, BlendMode.srcIn)),
              const SizedBox(height: 20),
              Text('Ничего не найдено', textAlign: TextAlign.center, style: TextStyle(fontSize: ChatifySizes.fontSizeBg, fontWeight: FontWeight.w400)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Попробуйте изменить запрос или проверить его написание',
                  textAlign: TextAlign.center, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
      );
    }


    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          for (final entry in groupedResults.entries) ...[
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
              child: Text(_getTitle(entry.key), style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400)),
            ),
            for (final result in entry.value)
              Material(
                color: ChatifyColors.transparent,
                child: InkWell(
                  splashFactory: NoSplash.splashFactory,
                  splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                  onTap: () => onResultTap?.call(result),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black,
                          backgroundImage: result.avatarUrl != null && result.avatarUrl!.isNotEmpty ? NetworkImage(result.avatarUrl!) : null,
                          child: result.avatarUrl == null || result.avatarUrl!.isEmpty
                            ? SvgPicture.asset(ChatifyVectors.masterBot, width: 40, height: 40, colorFilter: ColorFilter.mode(ChatifyColors.black, BlendMode.srcIn))
                            : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(result.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                                  SizedBox(width: 4),
                                  SvgPicture.asset(ChatifyVectors.starburstCheck, width: 18, height: 18, colorFilter: ColorFilter.mode(ChatifyColors.blue, BlendMode.srcIn)),
                                ],
                              ),
                              if (result.subtitle != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(result.subtitle!, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

