import 'package:material_ui/material_ui.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';

class CallsFAB extends StatelessWidget {
  final bool isEmpty;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const CallsFAB({
    super.key,
    required this.isEmpty,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: isEmpty
        ? FloatingActionButton(
            heroTag: 'calls',
            onPressed: onPressed,
            elevation: 2,
            backgroundColor: backgroundColor,
            foregroundColor: ChatifyColors.white,
            child: const Icon(Icons.add_ic_call_rounded, color: ChatifyColors.black, size: 26),
          )
        : FloatingActionButton.extended(
            heroTag: 'calls',
            onPressed: onPressed,
            elevation: 2,
            backgroundColor: backgroundColor,
            foregroundColor: ChatifyColors.white,
            icon: const Icon(Icons.add_ic_call_rounded, color: ChatifyColors.black, size: 26),
            label: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text('Начать звонок', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: ChatifyColors.black, fontWeight: FontWeight.w400)),
            ),
          ),
    );
  }
}
