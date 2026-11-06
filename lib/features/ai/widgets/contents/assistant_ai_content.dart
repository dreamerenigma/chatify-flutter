import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../models/ai_category.dart';
import '../../widgets/icons/assistant_ai_animated_icon.dart';

class AssistantAIContent extends StatelessWidget {
  final ValueChanged<String>? onCategorySelected;

  const AssistantAIContent({
    super.key,
    this.onCategorySelected,
  });

  static final List<AICategoryModel> categories = [
    AICategoryModel(
      icon: '🎤',
      title: 'Всё о K-pop',
      prompt: 'Помоги мне что-нибудь написать',
    ),
    const AICategoryModel(
      icon: '📺',
      title: 'Рекомендации хоррор-сериалов',
      prompt: 'Помоги придумать креативные идеи',
    ),
    const AICategoryModel(
      icon: '🌐',
      title: 'Как создать веб-сайт',
      prompt: 'Помоги написать или отладить код',
    ),
    const AICategoryModel(
      icon: '🌧️',
      title: 'Идеи для дождливого дня',
      prompt: 'Научи меня чему-то новому',
    ),
    const AICategoryModel(
      icon: '🏮',
      title: 'Представь будущее в винтажном стиле',
      prompt: 'Помоги перевести текст',
    ),
    const AICategoryModel(
      icon: '🚗',
      title: 'Спортивные автомобили',
      prompt: 'Помоги составить краткое содержание текста',
    ),
    const AICategoryModel(
      icon: '🧳',
      title: 'Выбор стиля интерьера',
      prompt: 'Помоги с рабочей задачей',
    ),
    const AICategoryModel(
      icon: '🎵',
      title: 'Как лучше петь',
      prompt: 'Помоги создать что-то оригинальное',
    ),
    const AICategoryModel(
      icon: '🌸',
      title: 'Аниме',
      prompt: 'Помоги изучить тему',
    ),
    const AICategoryModel(
      icon: '🪴',
      title: 'Комнатные растения',
      prompt: 'Мне нужен совет',
    ),
    const AICategoryModel(
      icon: '🛠️',
      title: 'Мебель своими руками',
      prompt: 'Помоги составить план',
    ),
    const AICategoryModel(
      icon: '🧠',
      title: 'Как улучшить концентрацию',
      prompt: 'У меня есть вопрос',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const AssistantAiAnimatedIcon(size: 100),
            const SizedBox(height: 15),
            Text(
              'Спросите Chatify AI о чём угодно',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: ChatifySizes.fontSizeGl, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 35),
            _buildHorizontalCategoryList(context, categories.sublist(0, 4)),
            const SizedBox(height: 12),
            _buildHorizontalCategoryList(context, categories.sublist(4, 8)),
            const SizedBox(height: 12),
            _buildHorizontalCategoryList(context, categories.sublist(8, 12)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalCategoryList(BuildContext context, List<AICategoryModel> items) {
    return SizedBox(
      height: 42,
      child: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            return SizedBox(width: 220, child: _buildCategoryCard(context, items[index]));
          },
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, AICategoryModel category) {
    return Material(
      color: ChatifyColors.transparent,
      borderRadius: BorderRadius.circular(50),
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        borderRadius: BorderRadius.circular(50),
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: () {
          onCategorySelected?.call(category.prompt);
        },
        child: Ink(
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.popupColorDark : ChatifyColors.lightGrey,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey),
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), blurRadius: 3, spreadRadius: 1)],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 38,
                  height: 38,
                  child: Center(child: Text(category.icon, style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400))),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    category.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
