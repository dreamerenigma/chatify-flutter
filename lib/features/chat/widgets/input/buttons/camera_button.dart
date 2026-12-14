import 'dart:io';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../domain/targets/chat_target.dart';
import '../../../../../routes/custom_page_route.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../updates/widgets/images/camera_screen.dart';

class CameraButton extends StatefulWidget {
  final ChatTarget chatTarget;
  final Function(File) onImagePicked;

  const CameraButton({
    super.key,
    required this.chatTarget,
    required this.onImagePicked,
  });

  @override
  CameraButtonState createState() => CameraButtonState();
}

class CameraButtonState extends State<CameraButton> {
  bool isUploading = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        Navigator.push(context, createPageRoute(CameraScreen(chatTarget: widget.chatTarget)));
      },
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
      visualDensity: VisualDensity.compact,
      splashRadius: 23,
      style: IconButton.styleFrom(shape: const CircleBorder(), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      icon: SvgPicture.asset(ChatifyVectors.cameraOutline, width: 25, height: 25, colorFilter: ColorFilter.mode(ChatifyColors.textSecondary, BlendMode.srcIn)),
    );
  }
}
