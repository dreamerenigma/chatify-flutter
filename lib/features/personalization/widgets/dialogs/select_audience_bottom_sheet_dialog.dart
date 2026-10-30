import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../authentication/widgets/buttons/custom_radio_button.dart';
import '../../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'light_dialog.dart';

void showSelectAudienceBottomSheetDialog(BuildContext context, {required VoidCallback onEditExcept, required VoidCallback onEditOnly}) {
  String selectedAudience = 'contacts';

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16),
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 14),
                    Container(width: 36, height: 4, decoration: BoxDecoration(color: ChatifyColors.steelGrey, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(height: 38),
                    Text(
                      'Выбрать аудиторию',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    _buildAudienceOption(
                      context: context,
                      icon: Icons.person_outline_rounded,
                      title: 'Мои контакты',
                      value: 'contacts',
                      selectedAudience: selectedAudience,
                      onTap: () {
                        setState(() => selectedAudience = 'contacts');
                      },
                    ),
                    _buildAudienceOption(
                      context: context,
                      svgIcon: ChatifyVectors.personClose,
                      title: 'Контакты, кроме...',
                      value: 'except',
                      subtitle: 'Искл. 0',
                      selectedAudience: selectedAudience,
                      onTap: () {
                        setState(() => selectedAudience = 'except');
                      },
                      onEdit: () {
                        Navigator.pop(sheetContext);
                        onEditExcept();
                      },
                    ),
                    _buildAudienceOption(
                      context: context,
                      svgIcon: ChatifyVectors.personCheck,
                      title: 'Только...',
                      value: 'only',
                      subtitle: 'Вкл. 0',
                      selectedAudience: selectedAudience,
                      onTap: () {
                        setState(() => selectedAudience = 'only');
                      },
                      onEdit: () {
                        Navigator.pop(sheetContext);
                        onEditOnly();
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _buildAudienceOption({
  required BuildContext context,
  IconData? icon,
  String? svgIcon,
  required String title,
  required String value,
  required String selectedAudience,
  required VoidCallback onTap,
  String? subtitle,
  VoidCallback? onEdit,
}) {
  final iconColor = context.isDarkMode ? ChatifyColors.white : ChatifyColors.black;
  final secondaryColor = colorsController.getColor(colorsController.selectedColorScheme.value);

  return Material(
    color: ChatifyColors.transparent,
    child: InkWell(
      splashFactory: NoSplash.splashFactory,
      splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
      highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha(38) : ChatifyColors.grey,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 5, top: 10, bottom: 10),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(shape: BoxShape.circle, color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey.withValues(alpha: 0.25)),
              alignment: Alignment.center,
              child: svgIcon != null
                ? SvgPicture.asset(svgIcon, width: 22, height: 22, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn))
                : Icon(icon ?? Icons.person_outline_rounded, size: 22, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: iconColor, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                  if (subtitle != null && onEdit != null) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(subtitle, style: TextStyle(color: secondaryColor, fontSize: 13)),
                        const SizedBox(width: 5),
                        Text('·', style: TextStyle(color: secondaryColor, fontSize: 13)),
                        const SizedBox(width: 5),
                        InkWell(
                          onTap: onEdit,
                          splashFactory: NoSplash.splashFactory,
                          child: Text('Изменить', style: TextStyle(color: secondaryColor, fontSize: 13, fontWeight: FontWeight.w400)),
                        ),
                        InkWell(
                          onTap: onEdit,
                          splashFactory: NoSplash.splashFactory,
                          child: Icon(Icons.keyboard_arrow_right_rounded, size: 17, color: secondaryColor),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 40,
              child: CustomRadioButton(
                title: '',
                imagePath: '',
                value: value,
                groupValue: selectedAudience,
                padding: EdgeInsets.zero,
                showVerticalMargin: false,
                radioTextSpacing: 0,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    onTap();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
