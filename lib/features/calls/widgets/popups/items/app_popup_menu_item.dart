import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_sizes.dart';

class AppPopupMenuItem extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Widget? icon;
  final Color? color;
  final double? fontSize;
  final Widget? trailing;

  const AppPopupMenuItem({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    this.color,
    this.fontSize,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final defaultColor = context.isDarkMode ? ChatifyColors.white : ChatifyColors.black;
    final itemColor = color ?? defaultColor;

    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        borderRadius: BorderRadius.circular(ChatifySizes.inputFieldRadius),
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.25 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.25 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.25 * 255).toInt()) : ChatifyColors.grey,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (icon != null) ...[
                IconTheme(data: IconThemeData(color: itemColor, size: 22), child: icon!),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.left, style: TextStyle(color: itemColor, fontSize: fontSize ?? 17, fontWeight: FontWeight.w400)),
              ),
              if (trailing != null) ...[
                trailing!,
              ]
            ],
          ),
        ),
      ),
    );
  }

  static PopupMenuDivider divider() => const PopupMenuDivider(height: 1, indent: 12, endIndent: 15);
}

