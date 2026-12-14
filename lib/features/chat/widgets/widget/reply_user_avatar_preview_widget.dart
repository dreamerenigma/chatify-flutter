import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../api/apis.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../models/user_model.dart';

class ReplyUserAvatarPreviewWidget extends StatefulWidget {
  final UserModel user;

  const ReplyUserAvatarPreviewWidget({
    super.key,
    required this.user,
  });

  @override
  State<ReplyUserAvatarPreviewWidget> createState() => _ReplyUserAvatarPreviewWidgetState();
}

class _ReplyUserAvatarPreviewWidgetState extends State<ReplyUserAvatarPreviewWidget> {
  bool _isLoadingProfileImage = false;
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final imagePath = widget.user.image.trim();

    if (imagePath.isEmpty) {
      return;
    }

    if (mounted) {
      setState(() {
        _isLoadingProfileImage = true;
      });
    }

    try {
      final url = await APIs.getMediaUrl(imagePath);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = url;
        _isLoadingProfileImage = false;
      });
    } catch (e, stackTrace) {
      log('PROFILE IMAGE URL ERROR: $e', stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = null;
        _isLoadingProfileImage = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12)),
      child: SizedBox(
        width: 50,
        height: 50,
        child: widget.user.image.isEmpty
          ? _buildPlaceholder()
          : Image.network(
              _profileImageUrl ?? '',
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildPlaceholder();
              },
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return Container(
                  alignment: Alignment.center,
                  color: ChatifyColors.transparent,
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)),
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return SizedBox(
      width: 50,
      height: 50,
      child: SvgPicture.asset(ChatifyVectors.profile, width: 50, height: 50, fit: BoxFit.fill),
    );
  }
}
