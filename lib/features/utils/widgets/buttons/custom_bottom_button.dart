import 'package:chatify/common/widgets/animations/scale_on_tap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class CustomBottomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool enabled;
  final Widget? icon;
  final EdgeInsetsGeometry? padding;

  const CustomBottomButton({
    super.key,
    required this.text,
    required this.onTap,
    this.enabled = true,
    this.icon,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = enabled ? colorsController.getColor(colorsController.selectedColorScheme.value): ChatifyColors.nightGrey;
    final Color textColor = enabled ? ChatifyColors.black : ChatifyColors.softNight;

    return Padding(
      padding: padding ?? const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
      child: ScaleOnTap(
        scaleFactor: 0.99,
        onTap: () {
          if (enabled) {
            onTap?.call();
          }
        },
        child: SizedBox(
          width: double.infinity,
          child: Material(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(30),
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              splashFactory: NoSplash.splashFactory,
              splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
              onTap: enabled ? onTap : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      icon!,
                      const SizedBox(width: 8),
                    ],
                    Text(text, style: TextStyle(color: textColor, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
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

