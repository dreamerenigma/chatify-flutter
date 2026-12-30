import 'dart:developer';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:chatify/domain/targets/chat_target.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/chat/widgets/input/buttons/camera_button.dart';
import 'package:chatify/features/chat/widgets/input/buttons/chat_input_attachments_button.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getxify/getxify.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_sounds.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/devices/device_utility.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class ChannelChatInput extends StatefulWidget {
  final ChannelModel channel;
  final FocusNode focusNode;
  final ChatTarget chatTarget;
  final Future<void> Function(String text) onSendMessage;
  final bool showAppsButton;

  const ChannelChatInput({
    super.key,
    required this.channel,
    required this.focusNode,
    required this.onSendMessage,
    required this.chatTarget,
    this.showAppsButton = true,
  });

  @override
  State<ChannelChatInput> createState() => _ChannelChatInputState();
}

class _ChannelChatInputState extends State<ChannelChatInput> {
  final TextEditingController textController = TextEditingController();
  final AudioPlayer audioPlayer = AudioPlayer();
  bool showEmoji = false;
  bool isSending = false;
  bool isUploading = false;

  ChatTarget get chatTarget => widget.chatTarget;

  bool get hasText => textController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    textController.removeListener(_onTextChanged);
    textController.dispose();
    audioPlayer.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> handleImagePicked(File image) async {
    setState(() => isUploading = true);

    try {
      await widget.chatTarget.sendImage(image);
    } finally {
      if (mounted) {
        setState(() => isUploading = false);
      }
    }
  }

  Future<void> sendMessage() async {
    if (!hasText || isSending) return;

    final text = textController.text.trim();

    setState(() {
      isSending = true;
    });

    try {
      await widget.onSendMessage(text);

      if (!mounted) return;

      textController.clear();

      await audioPlayer.play(AssetSource(ChatifySounds.sendMessage),);
    } catch (e, stackTrace) {
      log('CHANNEL INPUT SEND ERROR: $e', stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  void toggleEmojiKeyboard() {
    if (showEmoji) {
      widget.focusNode.requestFocus();
    } else {
      widget.focusNode.unfocus();
    }

    setState(() {
      showEmoji = !showEmoji;
    });
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = colorsController.getColor(colorsController.selectedColorScheme.value);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 8, right: 14, top: DeviceUtils.getScreenHeight(context) * .005, bottom: DeviceUtils.getScreenHeight(context) * .005),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(left: 4, right: 4, top: 0, bottom: 4),
                  color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 2, right: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: toggleEmojiKeyboard,
                          icon: SvgPicture.asset(ChatifyVectors.emojiSticker, width: 24, height: 24, colorFilter: const ColorFilter.mode(ChatifyColors.textSecondary, BlendMode.srcIn)),
                        ),
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 50, maxHeight: 120),
                            child: TextSelectionTheme(
                              data: TextSelectionThemeData(cursorColor: primaryColor, selectionColor: primaryColor, selectionHandleColor: primaryColor),
                              child: TextField(
                                controller: textController,
                                focusNode: widget.focusNode,
                                readOnly: isSending,
                                autofocus: false,
                                keyboardType: TextInputType.multiline,
                                textCapitalization:
                                TextCapitalization.sentences,
                                maxLines: null,
                                cursorColor: primaryColor,
                                style: TextStyle(color: context.isDarkMode ? ChatifyColors.grey : ChatifyColors.black, fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400, height: 1.2),
                                decoration: InputDecoration(
                                  hintText: 'Новое сообщение...',
                                  hintStyle: TextStyle(color: ChatifyColors.textSecondary, fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.only(top: 2),
                                ),
                                onTap: () {
                                  if (showEmoji) {
                                    setState(() {
                                      showEmoji = false;
                                    });
                                  }
                                },
                                onSubmitted: (_) => sendMessage(),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8, right: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ChatInputAttachments(
                                chatTarget: widget.chatTarget,
                                channel: widget.channel,
                                isUploading: isUploading,
                                setUploading: (value) {
                                  setState(() {
                                    isUploading = value;
                                  });
                                },
                              ),
                              SizedBox(width: 2),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                reverseDuration: const Duration(milliseconds: 180),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  final offsetAnimation = Tween<Offset>(begin: const Offset(0.6, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

                                  return FadeTransition(opacity: animation, child: SlideTransition(position: offsetAnimation, child: child));
                                },
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                reverseDuration: const Duration(milliseconds: 180),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  final offsetAnimation = Tween<Offset>(begin: const Offset(0.6, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

                                  return FadeTransition(opacity: animation, child: SlideTransition(position: offsetAnimation, child: child));
                                },
                                child: (!hasText)
                                  ? CameraButton(key: const ValueKey('camera-visible'), onImagePicked: handleImagePicked, chatTarget: chatTarget)
                                  : const SizedBox(key: ValueKey('camera-hidden'), width: 0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: hasText && !isSending ? sendMessage : null,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: CircleAvatar(
                    backgroundColor: primaryColor,
                    radius: 24,
                    child: isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(ChatifyColors.black), strokeWidth: 3),
                        )
                      : Icon(hasText ? Icons.send : Icons.mic, color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, size: hasText ? 21 : 25),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showEmoji)
          EmojiPicker(
            textEditingController: textController,
            config: Config(
              height: MediaQuery.of(context).size.height * 0.35,
              checkPlatformCompatibility: true,
              emojiViewConfig: EmojiViewConfig(
                columns: 8,
                emojiSizeMax: 32 * (defaultTargetPlatform == TargetPlatform.iOS ? 1.30 : 1.0),
                backgroundColor: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.white,
              ),
              categoryViewConfig: CategoryViewConfig(backgroundColor: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.white),
              bottomActionBarConfig: BottomActionBarConfig(backgroundColor: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.white, buttonColor: ChatifyColors.transparent),
              skinToneConfig: SkinToneConfig(dialogBackgroundColor: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.white),
              customBackspaceIcon: const Icon(Icons.backspace_outlined, size: 25, color: ChatifyColors.white),
            ),
          ),
      ],
    );
  }
}
