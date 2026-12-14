import 'package:audioplayers/audioplayers.dart';
import 'package:chatify/features/chat/models/message_model.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../../api/apis.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_sizes.dart';
import '../../../../../utils/popups/dialogs.dart';
import '../../../../api/chat_api.dart';
import '../../../../core/enums/message_type.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/devices/device_utility.dart';
import '../../../chat/models/user_model.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';

class DetailImageInput extends StatefulWidget {
  final UserModel user;
  final FocusNode focusNode;
  final VoidCallback onToggleEmojiKeyboard;

  const DetailImageInput({
    super.key,
    required this.user,
    required this.focusNode,
    required this.onToggleEmojiKeyboard,
  });

  @override
  DetailImageInputState createState() => DetailImageInputState();
}

class DetailImageInputState extends State<DetailImageInput> {
  final TextEditingController textController = TextEditingController();
  final focusNode = FocusNode();
  final AudioPlayer audioPlayer = AudioPlayer();
  late final UserModel user;
  late final ValueChanged<bool> setUploading;
  bool isTyping = false;
  bool sendWithEnter = false;
  bool showEmoji = false, isUploading = false;
  List<MessageModel> list = [];

  @override
  void initState() {
    super.initState();
    user = widget.user;
    focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    textController.dispose();
    focusNode.removeListener(_handleFocusChange);
    focusNode.dispose();
    audioPlayer.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (focusNode.hasFocus) {
      setState(() {
        showEmoji = false;
      });
    }
  }

  void sendMessage() {
    if (textController.text.isNotEmpty) {
      if (list.isEmpty) {
        APIs.sendFirstMessage(widget.user, textController.text, MessageType.text);
      } else {
        ChatApi.sendMessage(widget.user, textController.text, MessageType.text);
      }
      textController.clear();
      setState(() {
        isTyping = false;
      });
    } else {
      Dialogs.showSnackbar(context, S.of(context).pleaseEnterTextMessage);
    }
  }

  void toggleEmojiKeyboard() {
    if (showEmoji) {
      focusNode.requestFocus();
    } else {
      focusNode.unfocus();
    }
    setState(() {
      showEmoji = !showEmoji;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (showEmoji) {
          setState(() {
            showEmoji = false;
            focusNode.unfocus();
          });
        }
      },
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: DeviceUtils.getScreenWidth(context) * .015,
                right: DeviceUtils.getScreenWidth(context) * .015,
                bottom: DeviceUtils.getScreenHeight(context) * .01,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      color: context.isDarkMode ? ChatifyColors.blackGrey : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: toggleEmojiKeyboard,
                            icon: showEmoji
                              ? const Icon(Icons.keyboard, size: 25, color: ChatifyColors.white)
                              : focusNode.hasFocus
                                ? const Icon(Icons.emoji_emotions_outlined, size: 25, color: ChatifyColors.white)
                                : SvgPicture.asset(ChatifyVectors.imagePlus, width: 25, height: 25, colorFilter: const ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn,),
                            ),
                          ),
                          Expanded(
                            child: TextSelectionTheme(
                              data: TextSelectionThemeData(
                                cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                selectionColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.3 * 255).toInt()),
                                selectionHandleColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                              ),
                              child: TextField(
                                controller: textController,
                                focusNode: focusNode,
                                keyboardType: TextInputType.multiline,
                                maxLines: null,
                                cursorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                decoration: InputDecoration(
                                  hintText: S.of(context).addSignature,
                                  hintStyle: TextStyle(color: ChatifyColors.white, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                ),
                                textCapitalization: TextCapitalization.sentences,
                                style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                onTap: () {
                                  if (showEmoji) {
                                    setState(() {
                                      showEmoji = false;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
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
                  customBackspaceIcon: Icon(Icons.backspace_outlined, size: 25, color: ChatifyColors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

