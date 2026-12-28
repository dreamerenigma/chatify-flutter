import 'package:getxify/getxify.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../utils/constants/app_colors.dart';

class InfoMessage extends StatelessWidget {
  final String title;
  final String? description;
  final VoidCallback? onTap;
  final Widget? icon;
  final double maxWidth;

  const InfoMessage({
    super.key,
    required this.title,
    this.description,
    this.onTap,
    this.icon,
    this.maxWidth = 320,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Material(
          color: ChatifyColors.transparent,
          child: InkWell(
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha(38) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha(38) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha(38) : ChatifyColors.steelGrey,
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha(26), blurRadius: 3, spreadRadius: 1)],
              ),
              child: RichText(
                textAlign: TextAlign.center,
                softWrap: true,
                text: TextSpan(
                  children: [
                    if (icon != null)
                      WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: const EdgeInsets.only(right: 6), child: icon!)),
                    TextSpan(text: title, style: TextStyle(color: ChatifyColors.primary, fontSize: 13, fontWeight: FontWeight.w400, height: 1.3)),
                    if (description != null && description!.isNotEmpty)
                      TextSpan(text: '\n$description', style: TextStyle(color: ChatifyColors.primary, fontSize: 13, fontWeight: FontWeight.w400, height: 1.3)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
