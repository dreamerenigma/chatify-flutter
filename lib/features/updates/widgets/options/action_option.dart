import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../utils/constants/app_colors.dart';

class ActionOption extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final String? svgAsset;
  final double width;
  final double height;
  final double? labelWidth;
  final double fontSize;
  final bool showIconBackground;
  final Color? iconColor;

  const ActionOption({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.svgAsset,
    this.width = 65,
    this.height = 50,
    this.labelWidth,
    this.fontSize = 12,
    this.showIconBackground = false,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: width,
          height: height,
          child: Material(
            color: ChatifyColors.blackGrey,
            borderRadius: BorderRadius.circular(40),
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              borderRadius: BorderRadius.circular(40),
              splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
              highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
              onTap: onTap,
              child: Center( child: _buildIcon(context)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: labelWidth ?? width,
          child: Text(label, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w400, height: 1.2), textAlign: TextAlign.center),
        ),
      ],
    );
  }

  Widget _buildIcon(BuildContext context) {
    final effectiveIconColor = iconColor ?? (context.isDarkMode ? ChatifyColors.white : ChatifyColors.black);
    final iconWidget = svgAsset != null
      ? SvgPicture.asset(svgAsset!, width: 26, height: 26, colorFilter: ColorFilter.mode(effectiveIconColor, BlendMode.srcIn))
      : Icon(icon, size: 25, color: effectiveIconColor);

    if (!showIconBackground) return iconWidget;

    return Container(
      width: 75,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.lightGrey, borderRadius: BorderRadius.circular(35)),
      child: iconWidget,
    );
  }
}
