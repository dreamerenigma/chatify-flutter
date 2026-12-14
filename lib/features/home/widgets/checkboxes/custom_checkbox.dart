import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class CustomCheckbox extends StatefulWidget {
  final int? index;
  final RxList<bool> selectedOptions;
  final void Function(bool) onChanged;

  const CustomCheckbox({
    super.key,
    this.index,
    required this.selectedOptions,
    required this.onChanged,
  });

  @override
  State<CustomCheckbox> createState() => _CustomCheckboxState();
}

class _CustomCheckboxState extends State<CustomCheckbox> {
  final RxBool isHovered = false.obs;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final index = widget.index;
      final selected = index != null && index >= 0 && index < widget.selectedOptions.length
        ? widget.selectedOptions[index]
        : widget.selectedOptions.any((value) => value);
      final color = colorsController.getColor(colorsController.selectedColorScheme.value);

      return MouseRegion(
        onEnter: (_) => isHovered.value = true,
        onExit: (_) => isHovered.value = false,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          mouseCursor: SystemMouseCursors.basic,
          splashFactory: NoSplash.splashFactory,
          splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
          onTap: () {
            final newValue = !selected;
            widget.selectedOptions[widget.index!] = newValue;
            widget.onChanged(newValue);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 21,
            height: 21,
            decoration: BoxDecoration(
              color: selected ? color : isHovered.value ? ChatifyColors.darkerGrey.withAlpha((0.2 * 255).toInt()) : ChatifyColors.transparent,
              border: Border.all(color: selected ? color : ChatifyColors.darkerGrey, width: 1),
              borderRadius: BorderRadius.circular(5),
            ),
            child: selected ? Icon(Icons.check_rounded, size: 16, color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.lightGrey) : null,
          ),
        ),
      );
    });
  }
}


