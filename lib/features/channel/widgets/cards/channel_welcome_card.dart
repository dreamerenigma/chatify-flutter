import 'dart:developer';
import 'package:chatify/api/apis.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/buttons/custom_scale_button.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import 'package:material_ui/material_ui.dart';

class ChannelWelcomeCard extends StatefulWidget {
  final ChannelModel channel;
  final VoidCallback? onEditImage;
  final VoidCallback? onShowMore;
  final VoidCallback? onShareLink;
  final VoidCallback? onShareStatus;
  final VoidCallback? onInviteAdmin;
  final bool hasAdmins;

  const ChannelWelcomeCard({
    super.key,
    required this.channel,
    this.onEditImage,
    this.onShowMore,
    this.onShareLink,
    this.onShareStatus,
    this.onInviteAdmin,
    this.hasAdmins = false,
  });

  @override
  State<ChannelWelcomeCard> createState() => _ChannelWelcomeCardState();
}

class _ChannelWelcomeCardState extends State<ChannelWelcomeCard> {
  String? _imageUrl;
  bool _isLoadingImage = false;

  @override
  void initState() {
    super.initState();
    _loadChannelImage();
  }

  @override
  void didUpdateWidget(covariant ChannelWelcomeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.channel.image != widget.channel.image) {
      _loadChannelImage();
    }
  }

  Future<void> _loadChannelImage() async {
    final path = widget.channel.image.trim();

    if (path.isEmpty) {
      setState(() {
        _imageUrl = null;
        _isLoadingImage = false;
      });
      return;
    }

    setState(() => _isLoadingImage = true);

    try {
      final url = await APIs.mediaService.getUrl(path);

      if (!mounted) return;

      setState(() {
        _imageUrl = url;
        _isLoadingImage = false;
      });
    } catch (e) {
      log('Channel image error: $e');

      if (!mounted) return;

      setState(() {
        _imageUrl = null;
        _isLoadingImage = false;
      });
    }
  }

  Widget _buildAvatar(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: widget.onEditImage,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(shape: BoxShape.circle, color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey.withAlpha(35)),
              clipBehavior: Clip.antiAlias,
              child: _isLoadingImage
                ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3))
                : _imageUrl != null
                  ? Image.network(_imageUrl!, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_, _, _) => _buildPlaceholder())
                  : _buildPlaceholder(),
            ),
          ),
          if (widget.channel.image.trim().isEmpty)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorsController.getColor(colorsController.selectedColorScheme.value),
                  border: Border.all(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, width: 1.5),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: widget.onEditImage,
                  icon: const Icon(Icons.camera_alt_outlined, size: 20),
                  color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: SvgPicture.asset(ChatifyVectors.channel, width: 30, height: 30, colorFilter: const ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
    );
  }

  Widget _buildActionButton({required String label, required Widget icon, required VoidCallback? onPressed}) {
    final color = colorsController.getColor(colorsController.selectedColorScheme.value);

    return SizedBox(
      width: double.infinity,
      child: CustomScaleButton(
        onPressed: onPressed ?? () {},
        icon: icon,
        label: Text(label, style: TextStyle(color: color, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
        style: OutlinedButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          foregroundColor: color.withValues(alpha: 0.5),
          alignment: Alignment.center,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          side: BorderSide(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.darkGrey),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(left: 12, right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      decoration: BoxDecoration(
        color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha(20), blurRadius: 4, spreadRadius: 1)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAvatar(context),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "Добро пожаловать в '${widget.channel.name}'",
              textAlign: TextAlign.center,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 17, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Начните с добавления значка и описания, а также напишите своё первое обновление. Приглашайте людей, поделившись с ними своей ссылкой.',
            textAlign: TextAlign.center,
            style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.4),
          ),
          const SizedBox(height: 20),
          if (widget.channel.description.trim().isEmpty) ...[
            _buildActionButton(
              label: 'Добавить описание',
              icon: Icon(Icons.edit_outlined, size: 20, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
              onPressed: widget.onShowMore,
            ),
          ],
          const SizedBox(height: 8),
          _buildActionButton(
            label: 'Поделиться ссылкой',
            icon: Icon(Icons.link, size: 20, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
            onPressed: widget.onShareLink,
          ),
          const SizedBox(height: 8),
          _buildActionButton(
            label: 'Поделиться в статусе',
            icon: SvgPicture.asset(ChatifyVectors.statusAdd, width: 23, height: 23, colorFilter: ColorFilter.mode(colorsController.getColor(colorsController.selectedColorScheme.value), BlendMode.srcIn)),
            onPressed: widget.onShareStatus,
          ),
          if (!widget.hasAdmins) ...[
            const SizedBox(height: 8),
            _buildActionButton(
              label: 'Пригласить админов',
              icon: Icon(Icons.add_rounded, size: 25, color: colorsController.getColor(colorsController.selectedColorScheme.value)),
              onPressed: widget.onInviteAdmin,
            ),
          ],
        ],
      ),
    );
  }
}
