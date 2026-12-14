import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../domain/targets/chat_target.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../mini_apps/widgets/dialogs/open_apps_bottom_sheet_dialog.dart';

class AppsButton extends StatefulWidget {
  final ChatTarget chatTarget;

  const AppsButton({
    super.key,
    required this.chatTarget,
  });

  @override
  AppsButtonState createState() => AppsButtonState();
}

class AppsButtonState extends State<AppsButton> {
  bool isUploading = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        showOpenAppsBottomSheetDialog(context: context, chatTarget: widget.chatTarget);
      },
      padding: EdgeInsets.all(8),
      constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
      visualDensity: VisualDensity.compact,
      splashRadius: 23,
      style: IconButton.styleFrom(shape: const CircleBorder(), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      icon: SvgPicture.asset(ChatifyVectors.apps, width: 23, height: 23, colorFilter: ColorFilter.mode(ChatifyColors.textSecondary, BlendMode.srcIn)),
    );
  }
}
