import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/personalization/widgets/dialogs/reset_statistics_dialog.dart';
import 'package:chatify/features/personalization/widgets/items/statistics_item.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  static const double _totalSent = 125.8;
  static const double _totalReceived = 248.6;

  static final List<StatisticsItem> _statistics = [
    StatisticsItem(
      title: 'Звонки',
      icon: Icon(Icons.call_outlined, size: 25, color: ChatifyColors.darkGrey),
      sent: 12.4,
      received: 18.6,
      sentCount: 19,
      receivedCount: 26,
      showCounts: true,
    ),
    StatisticsItem(
      title: 'Медиа',
      icon: SvgPicture.asset(ChatifyVectors.folderMedia, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
      sent: 35.2,
      received: 64.8,
      sentCount: 42,
      receivedCount: 58,
    ),
    StatisticsItem(
      title: 'Храналище Google',
      icon: SvgPicture.asset(ChatifyVectors.upload, width: 22, height: 22, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
      sent: 48.5,
      received: 112.3,
      sentCount: 12,
      receivedCount: 18,
    ),
    StatisticsItem(
      title: 'Сообщения',
      icon: SvgPicture.asset(ChatifyVectors.messageOutline, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
      sent: 8.7,
      received: 16.2,
      sentCount: 35,
      receivedCount: 49,
      showCounts: true,
      useSentReceivedLabels: true,
    ),
    StatisticsItem(
      title: 'Статус',
      icon: SvgPicture.asset(ChatifyVectors.statusOutline, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
      sent: 14.3,
      received: 24.5,
      sentCount: 8,
      receivedCount: 11,
      showCounts: true,
      useSentReceivedLabels: true,
    ),
    const StatisticsItem(
      title: 'Роуминг',
      icon: Icon(Icons.language_rounded, size: 25, color: ChatifyColors.darkGrey),
      sent: 6.7,
      received: 12.2,
      sentCount: 14,
      receivedCount: 21,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final total = _totalSent + _totalReceived;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            title: Text('Статистика', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
            titleSpacing: 0,
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: ScrollbarTheme(
          data: ScrollbarThemeData(thumbColor: WidgetStateProperty.all(ChatifyColors.darkerGrey)),
          child: Scrollbar(
            thickness: 4,
            thumbVisibility: false,
            child: ListView(
              children: [
                const SizedBox(height: 30),
                _buildOverview(context, total),
                const SizedBox(height: 20),
                CustomDivider(indent: 65, endIndent: 0, left: 0, right: 0, top: 5, bottom: 15),
                ..._statistics.map((item) => _buildCategoryStat(context, item, total)),
                const SizedBox(height: 5),
                CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 5, bottom: 10),
                Material(
                  color: ChatifyColors.transparent,
                  child: InkWell(
                    mouseCursor: SystemMouseCursors.basic,
                    splashFactory: NoSplash.splashFactory,
                    splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    onTap: () {
                      showResetStatisticsDialog(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 65, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Сбросить статистику', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          const SizedBox(height: 4),
                          Text('Последний сброс: Никогда', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverview(BuildContext context, double total) {
    return Padding(
      padding: const EdgeInsets.only(left: 60, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Статистика', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: NumberFormat('#,##0.0', 'ru_RU').format(total),
                  style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400),
                ),
                TextSpan(text: ' МБ', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildOverviewItem(icon: Icons.arrow_upward_rounded, title: 'Отправлено', value: _totalSent)),
              Expanded(child: _buildOverviewItem(icon: Icons.arrow_downward_rounded, title: 'Получено', value: _totalReceived)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewItem({required IconData icon, required String title, required double value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: ChatifyColors.darkGrey),
            const SizedBox(width: 5),
            Text(title, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ],
        ),
        Text('${NumberFormat('#,##0.0', 'ru_RU').format(value)} МБ', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
      ],
    );
  }

  Widget _buildCategoryStat(BuildContext context, StatisticsItem item, double total) {
    final categoryTotal = item.sent + item.received;
    final progress = total == 0 ? 0.0 : categoryTotal / total;
    final sentProgress = categoryTotal == 0 ? 0.0 : item.sent / categoryTotal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Column(
        children: [
          Row(
            children: [
              item.icon,
              const SizedBox(width: 20),
              Expanded(child: Text(item.title, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildDirectionValue(Icons.arrow_upward_rounded, item.sent),
                  const SizedBox(width: 12),
                  _buildDirectionValue(Icons.arrow_downward_rounded, item.received),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    height: 5,
                    width: double.infinity,
                    color: ChatifyColors.youngNight,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child:FractionallySizedBox(
                        widthFactor: progress.clamp(0.0, 1.0),
                        alignment: Alignment.centerLeft,
                        child: Container(decoration: BoxDecoration(color: colorsController.getColor(colorsController.selectedColorScheme.value), borderRadius: BorderRadius.circular(20))),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (item.showCounts) ...[
            const SizedBox(height: 9),
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Row(
                children: [
                  Text(
                    '${item.useSentReceivedLabels ? 'Отправлено' : 'Исходящих'}: ${item.sentCount}',
                    style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 13, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(width: 8),
                  Container(width: 2.5, height: 2.5, decoration: BoxDecoration(color: ChatifyColors.darkGrey, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(
                    '${item.useSentReceivedLabels ? 'Получено' : 'Входящих'}: ${item.receivedCount}',
                    style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 13, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDirectionValue(IconData icon, double value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: ChatifyColors.darkGrey),
        const SizedBox(width: 2),
        Text('${NumberFormat('#,##0.0', 'ru_RU').format(value)} МБ', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.darkGrey, fontWeight: FontWeight.w400)),
      ],
    );
  }
}
