import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatify/utils/popups/dialogs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import 'dart:developer';
import '../../../../../api/apis.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../../../../api/chat_api.dart';
import '../../../../core/enums/snack_bar_position_type.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../chat/models/user_model.dart';
import '../../../utils/widgets/dialogs/edit_image_bottom_dialog.dart';
import '../../controllers/photo_profile_controller.dart';
import '../../controllers/user_controller.dart';

class PhotoProfileScreen extends StatefulWidget {
  final String? image;
  final UserModel user;

  const PhotoProfileScreen({
    super.key,
    required this.image,
    required this.user,
  });

  @override
  State<PhotoProfileScreen> createState() => PhotoProfileScreenState();
}

class PhotoProfileScreenState extends State<PhotoProfileScreen> {
  bool isLoadingProfileImage = false;
  bool _isProfileImageLoaded = false;
  bool _isZoomed = false;
  String? profileImageUrl;
  TapDownDetails _doubleTapDetails = TapDownDetails();
  TransformationController transformationController = TransformationController();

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
        isLoadingProfileImage = true;
        _isProfileImageLoaded = false;
      });
    }

    try {
      final url = await APIs.getMediaUrl(imagePath).timeout(
        const Duration(seconds: 10),
      );

      if (!mounted) return;

      setState(() {
        profileImageUrl = url != null && url.isNotEmpty ? url : null;
        isLoadingProfileImage = false;
      });
    } catch (e, stackTrace) {
      log('PROFILE IMAGE URL ERROR: $e', stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        profileImageUrl = null;
        isLoadingProfileImage = false;
        _isProfileImageLoaded = false;
      });
    }
  }

  Future<void> deleteProfilePhoto() async {
    try {
      final image = widget.image;

      if (image == null || image.isEmpty) {
        log('Profile photo path is empty');
        return;
      }

      await ChatApi.deleteProfilePhoto(widget.user.id, image);

      Get.find<UserController>().clearUserImage();

      if (mounted) {
        CustomIconSnackBar.showAnimatedSnackBar(
          context,
          S.of(context).profilePhotoDeleted,
          icon: const Icon(BootstrapIcons.check_circle),
          iconColor: ChatifyColors.success,
          position: SnackBarPositionType.bottom,
          offset: 20,
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      log('${S.of(context).errorDeletingProfilePhoto}: $e');
      if (mounted) {
        Get.snackbar(S.of(context).error.replaceAll('!', ''), S.of(context).failedDeleteProfilePhoto);
      }
    }
  }

  void _handleDoubleTap() {
    if (_isZoomed) {
      setState(() {
        _isZoomed = false;
        transformationController.value = Matrix4.identity();
      });
      return;
    }

    final position = _doubleTapDetails.localPosition;

    const scale = 2.0;

    final matrix = Matrix4.identity()
      ..translateByDouble(position.dx, position.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-position.dx, -position.dy, 0, 1);

    setState(() {
      _isZoomed = true;
      transformationController.value = matrix;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PhotoProfileController(image: widget.image ?? '', user: widget.user));
    final currentUser = APIs.auth.currentUser;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: ChatifyColors.black,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.2 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            titleSpacing: 0,
            elevation: 0,
            backgroundColor: ChatifyColors.transparent,
            title: Text(S.of(context).profilePhoto, style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Get.back();
              },
            ),
            actions: [
              if (currentUser != null && currentUser.uid == widget.user.id && _isProfileImageLoaded)
                IconButton(
                  icon: const Icon(Icons.mode_edit_outlined),
                  onPressed: () {
                    showEditImageBottomDialog(
                      context,
                      title: 'Картинка профиля',
                      onImageSelected: (String value) {},
                      onEmojiSelected: (Color color, String emoji) {},
                      onDeletePressed: () {},
                    );
                  },
                ),
              if (_isProfileImageLoaded)
                IconButton(
                  icon: const Icon(Icons.share_outlined, size: 26),
                  onPressed: () {
                    controller.shareImage(context);
                  },
                ),
            ],
          ),
        ),
      ),
      body: Container(
        color: ChatifyColors.black,
        child: Center(
          child: Builder(
            builder: (context) {
              final imageUrl = profileImageUrl;
              final hasImage = imageUrl != null && imageUrl.isNotEmpty;

              if (!hasImage) {
                return Text(
                  S.of(context).noProfilePhoto,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ChatifyColors.darkGrey,
                    fontSize: ChatifySizes.fontSizeMd,
                    fontWeight: FontWeight.w400,
                  ),
                );
              }

              return GestureDetector(
                onDoubleTapDown: (details) => _doubleTapDetails = details,
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  transformationController: transformationController,
                  minScale: 1,
                  maxScale: 4,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: _isZoomed ? BoxFit.cover : BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    imageBuilder: (context, imageProvider) {
                      if (!_isProfileImageLoaded) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted || _isProfileImageLoaded) return;

                          setState(() {
                            _isProfileImageLoaded = true;
                          });
                        });
                      }

                      return Image(
                        image: imageProvider,
                        fit: _isZoomed ? BoxFit.cover : BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                      );
                    },
                    errorWidget: (context, url, error) {
                      if (_isProfileImageLoaded) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted) return;

                          setState(() {
                            _isProfileImageLoaded = false;
                          });
                        });
                      }

                      return Text(
                        S.of(context).noProfilePhoto,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ChatifyColors.darkGrey,
                          fontSize: ChatifySizes.fontSizeMd,
                          fontWeight: FontWeight.w400,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

