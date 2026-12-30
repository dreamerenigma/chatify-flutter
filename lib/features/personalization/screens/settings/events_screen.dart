import 'package:chatify/features/chat/models/user_model.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_color_assets.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class EventsScreen extends StatelessWidget {
  final UserModel user;

  const EventsScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);

          return Scaffold(
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: Container(
                decoration: BoxDecoration(
                  color: ChatifyColors.white,
                  boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
                ),
                child: AppBar(
                  titleSpacing: 0,
                  elevation: 0,
                  leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, size: 25), onPressed: () => Navigator.pop(context)),
                  title: Text('Мероприятия', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
                ),
              ),
            ),
            body: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: tabController,
                    builder: (context, child) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: [
                            _buildTab(context: context, controller: tabController, text: 'Все', index: 0),
                            _buildTab(context: context, controller: tabController, text: 'Запланированные звонки', index: 1),
                            _buildTab(context: context, controller: tabController, text: 'Нет ответа', index: 2),
                          ],
                        ),
                      );
                    },
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: tabController,
                      children: [
                        _buildAllEvents(context),
                        _buildScheduledCalls(),
                        _buildMissedCalls(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTab({required BuildContext context, required TabController controller, required String text, required int index}) {
    final isSelected = controller.index == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12,),
      child: Material(
        color: ChatifyColors.transparent,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          borderRadius: BorderRadius.circular(30),
          splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
          highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
          hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
          onTap: () => controller.animateTo(index),
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: isSelected ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.2 * 255).toInt())  : ChatifyColors.transparent,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: isSelected ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt())  : context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey, width: 1),
            ),
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: ChatifySizes.fontSizeSm,
                  fontWeight: FontWeight.w400,
                  color: isSelected ? context.isDarkMode ? ChatifyColors.white : ChatifyColors.black : ChatifyColors.darkGrey,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAllEvents(BuildContext context) {
    final now = DateTime.now();

    const months = ['ЯНВ.', 'ФЕВ.', 'МАР.', 'АПР.', 'МАЙ', 'ИЮН.', 'ИЮЛ.', 'АВГ.', 'СЕН.', 'ОКТ.', 'НОЯ.', 'ДЕК.'];

    return ListView(
      padding: const EdgeInsets.only(left: 8, right: 20, top: 16, bottom: 16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 42,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(months[now.month - 1], style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  Text(
                    now.day.toString(),
                    style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                decoration: BoxDecoration(
                  color: ChatifyColors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey, width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: SvgPicture.asset(colorsController.getAsset(ChatifyColorAssetsList.addEvent), width: 140, height: 140)),
                    const SizedBox(height: 8),
                    Text('Нет предстоящих мероприятий', textAlign: TextAlign.start, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(
                      'Здесь будут показывааться мероприятия, на которые вы приглашены.',
                      textAlign: TextAlign.start,
                      style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text('Прошедшие мероприятия', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
        ),
        const SizedBox(height: 14),
        _buildPastEvent(
          context,
          date: now.subtract(const Duration(days: 1)),
          title: 'Праздник',
          time: '09:00 - 21:00',
          city: 'Город',
          status: 'Автор',
        ),
        const SizedBox(height: 12),
        _buildPastEvent(
          context,
          date: now.subtract(const Duration(days: 2)),
          title: 'Встреча',
          time: '09:00 - 21:00',
          city: 'Ульяновск',
          status: 'Нет ответа',
        ),
        const SizedBox(height: 12),
        _buildPastEvent(
          context,
          date: now.subtract(const Duration(days: 2)),
          title: 'Встреча',
          time: '09:00 - 21:00',
          city: 'Ульяновск',
          status: 'Автор',
        ),
      ],
    );
  }

  Widget _buildScheduledCalls() {
    return Center(child: Text('Нет запланированных звонков', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)));
  }

  Widget _buildMissedCalls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Нет мероприятий, на которые можно было ответить',
            textAlign: TextAlign.center,
            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                DefaultTabController.of(context).animateTo(0);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                foregroundColor: ChatifyColors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                side: BorderSide.none,
              ),
              child: Text('Смотреть все мероприятия', style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPastEvent(BuildContext context, {required DateTime date, required String title, required String time, required String city, required String status}) {
    final isMissed = status == 'Нет ответа';

    const months = ['ЯНВ.', 'ФЕВ.', 'МАР.', 'АПР.', 'МАЙ', 'ИЮН.', 'ИЮЛ.', 'АВГ.', 'СЕН.', 'ОКТ.', 'НОЯ.', 'ДЕК.'];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 42,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(months[date.month - 1], style: TextStyle(color: ChatifyColors.softNight, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
              Text(date.day.toString(), style: TextStyle(color: ChatifyColors.softNight, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Material(
            color: ChatifyColors.transparent,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              mouseCursor: SystemMouseCursors.basic,
              borderRadius: BorderRadius.circular(12),
              splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: ChatifyColors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey, width: 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text(time, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                          const SizedBox(height: 2),
                          Text(city, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isMissed ? ChatifyColors.youngNight : colorsController.getColor(colorsController.selectedColorScheme.value).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        status,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: ChatifyColors.white.withValues(alpha: 0.4), fontSize: ChatifySizes.fontSizeXs, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
