import 'package:material_ui/material_ui.dart';

import '../../features/personalization/widgets/dialogs/light_dialog.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

class GifLoadingIndicator extends StatelessWidget {
  final String text;

  const GifLoadingIndicator({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
        Positioned(child: Text(text, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
      ],
    );
  }
}
