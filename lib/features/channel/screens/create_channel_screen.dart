import 'dart:developer';
import 'dart:io';
import 'package:chatify/api/channel_api.dart';
import 'package:chatify/core/enums/snack_bar_position_type.dart';
import 'package:chatify/features/channel/screens/channel_screen.dart';
import 'package:chatify/features/utils/widgets/dialogs/edit_image_bottom_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/generated/l10n/l10n.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:chatify/utils/popups/dialogs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import '../../../core/enums/custom_scale_button_type.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../chat/models/user_model.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/buttons/custom_scale_button.dart';

class CreateChannelScreen extends StatefulWidget {
  final UserModel user;

  const CreateChannelScreen({
    super.key,
    required this.user,
  });

  @override
  State<CreateChannelScreen> createState() => _CreateChannelScreenState();
}

class _CreateChannelScreenState extends State<CreateChannelScreen> {
  final TextEditingController _channelNameController = TextEditingController();
  final TextEditingController _channelDescriptionController = TextEditingController();
  bool _isCreatingChannel = false;
  String? _selectedImage;

  @override
  void dispose() {
    _channelNameController.dispose();
    _channelDescriptionController.dispose();
    super.dispose();
  }

  void _onImageSelected(String value) {
    setState(() {
      _selectedImage = value;
    });
  }

  void _onImageDeleted() {
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> _createChannel() async {
    final channelId = ChannelApi.channels.doc().id;
    final title = _channelNameController.text.trim();
    final description = _channelDescriptionController.text.trim();

    if (title.isEmpty || _isCreatingChannel) return;

    setState(() => _isCreatingChannel = true);

    Dialogs.showProgressBarDialog(context, title: S.of(context).pleaseWait);

    bool isProgressDialogOpen = true;

    try {
      String? picture;

      debugPrint('CHANNEL CREATE: step 1 — preparing image');

      if (_selectedImage != null) {
        picture = await ChannelApi.uploadChannelImage(
          channelId,
          File(_selectedImage!),
        );

        if (picture == null) {
          throw Exception('Не удалось загрузить изображение канала.');
        }
      }

      log('CHANNEL CREATE: step 2 — image uploaded: $picture');

      await ChannelApi.createChannel(channelId: channelId, title: title, description: description, picture: picture);

      log('CHANNEL CREATE: step 3 — Firestore document created');

      final channel = await ChannelApi.getChannelById(channelId);

      log('CHANNEL CREATE: step 4 — channel loaded: ${channel?.name}');

      if (!mounted) return;

      Navigator.pop(context);
      isProgressDialogOpen = false;

      if (channel == null) {
        throw Exception('Созданный канал не найден');
      }

      log('CHANNEL CREATE: step 5 — opening ChannelScreen');

      await Navigator.push(context, MaterialPageRoute(builder: (context) => ChannelScreen(channel: channel, user: widget.user)));

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e, stackTrace) {
      log('CHANNEL CREATE ERROR: $e');
      log('CHANNEL CREATE STACKTRACE: $stackTrace');

      if (!mounted) return;

      if (isProgressDialogOpen) {
        Navigator.pop(context);
        isProgressDialogOpen = false;
      }

      CustomIconSnackBar.showAnimatedSnackBar(
        context,
        'Ошибка. Не удалось создать канал. Попробуйте ещё раз.',
        icon: SvgPicture.asset(ChatifyVectors.closeCircle, width: 25, height: 25, colorFilter: const ColorFilter.mode(ChatifyColors.danger, BlendMode.srcIn)),
        iconColor: ChatifyColors.danger,
        position: SnackBarPositionType.bottom,
        offset: 20,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: AppBar(
            title: Text('Создать канал', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
            titleSpacing: 0,
            elevation: 0,
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: SizedBox(
                          width: 112,
                          height: 112,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  showEditImageBottomDialog(
                                    context,
                                    title: 'Картинка канала',
                                    onImageSelected: _onImageSelected,
                                    onEmojiSelected: (Color color, String emoji) {},
                                    onDeletePressed: _onImageDeleted,
                                  );
                                },
                                child: Container(
                                  width: 112,
                                  height: 112,
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey.withAlpha(35)),
                                  clipBehavior: Clip.antiAlias,
                                  child: _selectedImage != null
                                    ? Image.file(
                                        File(_selectedImage!),
                                        width: 112,
                                        height: 112,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Icon(Icons.broken_image_outlined, size: 34, color: ChatifyColors.darkGrey);
                                        },
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.all(28),
                                        child: SvgPicture.asset(ChatifyVectors.channel, width: 34, height: 34, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn)),
                                      ),
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colorsController.getColor(colorsController.selectedColorScheme.value),
                                    border: Border.all(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, width: 1.5),
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: () {
                                      showEditImageBottomDialog(
                                        context,
                                        title: 'Картинка канала',
                                        onImageSelected: _onImageSelected,
                                        onEmojiSelected: (Color color, String emoji) {},
                                        onDeletePressed: _onImageDeleted,
                                      );
                                    },
                                    icon: Icon(Icons.camera_alt_outlined, size: 25),
                                    color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),
                      TextSelectionTheme(
                        data: TextSelectionThemeData(
                          cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                          selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                          selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                        ),
                        child: TextField(
                          controller: _channelNameController,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 100,
                          style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                          onChanged: (_) {
                            setState(() {});
                          },
                          decoration: InputDecoration(
                            labelText: 'Название канала',
                            counterText: '',
                            suffixIcon: _channelNameController.text.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Center(
                                    widthFactor: 1,
                                    child: Text(
                                      '${100 - _channelNameController.text.length}',
                                      style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                                    ),
                                  ),
                                )
                              : null,
                            floatingLabelStyle: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                            labelStyle: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.grey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                            border: const UnderlineInputBorder(borderSide: BorderSide(color: ChatifyColors.darkerGrey)),
                            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: ChatifyColors.darkerGrey),),
                            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colorsController.getColor(colorsController.selectedColorScheme.value), width: 1.5)),
                            contentPadding: const EdgeInsets.only(left: 0, right: 0, top: 4, bottom: 0),
                            suffixIconConstraints: const BoxConstraints(minHeight: 30, minWidth: 30),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        decoration: BoxDecoration(
                          color: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.lightGrey,
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            TextSelectionTheme(
                              data: TextSelectionThemeData(
                                cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                                selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                              ),
                              child: TextField(
                                controller: _channelDescriptionController,
                                textCapitalization: TextCapitalization.sentences,
                                minLines: 4,
                                maxLines: 4,
                                maxLength: 255,
                                onChanged: (_) {
                                  setState(() {});
                                },
                                style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                decoration: InputDecoration(
                                  hintText: 'Опишите ваш канал. Описание канала будет полезным для ваших подписчиков.',
                                  hintStyle: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.grey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                  alignLabelWithHint: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                  counterText: '',
                                  border: const UnderlineInputBorder(),
                                  enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: ChatifyColors.darkerGrey)),
                                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: colorsController.getColor(colorsController.selectedColorScheme.value), width: 1.5)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8, top: 6, bottom: 8),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text('${_channelDescriptionController.text.length}/255', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 25, right: 25, top: 12, bottom: 16),
              child: SizedBox(
                width: double.infinity,
                child: CustomScaleButton(
                  onPressed: _isCreatingChannel ? null : _createChannel,
                  type: CustomScaleButtonType.filled,
                  keepColorWhenDisabled: true,
                  label: Text('Создать канал', style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
