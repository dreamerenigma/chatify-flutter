import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class InfoBannerCard extends StatelessWidget {
  final String? title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onActionTap;
  final VoidCallback? onClose;
  final String? iconAsset;
  final IconData? icon;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? iconColor;
  final double iconSize;

  const InfoBannerCard({
    super.key,
    this.title,
    required this.subtitle,
    this.actionText,
    this.onActionTap,
    this.onClose,
    this.iconAsset,
    this.icon,
    this.padding = const EdgeInsets.only(left: 20, right: 20, top: 8),
    this.backgroundColor,
    this.iconColor,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = colorsController.getColor(colorsController.selectedColorScheme.value);
    final containerColor = backgroundColor ?? primaryColor.withAlpha((0.2 * 255).toInt());
    final currentIconColor = iconColor ?? primaryColor;

    return Padding(
      padding: padding,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(color: containerColor, borderRadius: BorderRadius.circular(12)),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(right: onClose != null ? 31 : 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIcon(currentIconColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: title == null || title!.isEmpty ? MainAxisAlignment.center : MainAxisAlignment.start,
                      children: [
                        if (title != null && title!.isNotEmpty)
                          Text(title!, style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400, height: 1.5)),
                        const SizedBox(height: 2),
                        _buildMessage(context, primaryColor),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (onClose != null)
              Positioned(top: 0, right: 0, child: GestureDetector(onTap: onClose, child: Icon(Icons.close_rounded, size: 23, color: ChatifyColors.darkGrey))),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(Color primaryColor) {
    final iconWidget = iconAsset != null
      ? SvgPicture.asset(iconAsset!, width: iconSize, height: iconSize, colorFilter: ColorFilter.mode(primaryColor, BlendMode.srcIn))
      : icon != null ? Icon(icon, size: iconSize, color: primaryColor) : SizedBox(width: iconSize, height: iconSize);

    if (title == null || title!.isEmpty) {
      return Padding(padding: const EdgeInsets.only(top: 6), child: iconWidget);
    }

    return iconWidget;
  }

  Widget _buildMessage(BuildContext context, Color primaryColor) {
    if (actionText == null) {
      return Padding(
        padding: const EdgeInsets.only(right: 30),
        child: Text(subtitle, style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w400, height: 1.5)),
      );
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w400, height: 1.4),
        children: [
          TextSpan(text: subtitle, style: TextStyle(color: context.isDarkMode ? ChatifyColors.borderSecondary : ChatifyColors.black, fontSize: 15, fontWeight: FontWeight.w400, height: 1.4)),
          TextSpan(
            text: actionText,
            style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
            recognizer: TapGestureRecognizer()..onTap = onActionTap,
          ),
        ],
      ),
    );
  }
}

