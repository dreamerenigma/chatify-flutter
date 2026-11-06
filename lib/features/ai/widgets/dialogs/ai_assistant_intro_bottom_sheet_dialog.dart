import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../../utils/widgets/buttons/custom_scale_button.dart';
import '../../../utils/widgets/dividers/custom_divider.dart';
import '../../models/system_ai_model.dart';
import '../../screens/assistant_ai_chat_screen.dart';
import '../icons/assistant_ai_animated_icon.dart';

void showAIAssistantIntroBottomDialog(
  BuildContext context, {
  required List<SystemAIModel> aiAssistants,
  SystemAIModel? assistant,
  ValueChanged<SystemAIModel>? onContinue,
  VoidCallback? onPrivacyPolicyTap,
  VoidCallback? onTermsTap,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    showDragHandle: false,
    backgroundColor: ChatifyColors.transparent,
    barrierColor: ChatifyColors.black,
    builder: (sheetContext) {
      final isDarkMode = sheetContext.isDarkMode;
      final backgroundColor = isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white;
      final textColor = isDarkMode ? ChatifyColors.white : ChatifyColors.black;
      final secondaryColor = isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.softGrey;
      final linkColor = ChatifyColors.lightBlueLink;

      return SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.95),
          decoration: BoxDecoration(color: backgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 7),
              Container(width: 36, height: 4, decoration: BoxDecoration(color: ChatifyColors.steelGrey, borderRadius: BorderRadius.circular(2))),
              SizedBox(
                height: 28,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      right: 8,
                      child: IconButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                        },
                        icon: Icon(Icons.close_rounded, size: 28, color: secondaryColor),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ScrollConfiguration(
                  behavior: NoGlowScrollBehavior(),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        const AssistantAiAnimatedIcon(size: 100),
                        const SizedBox(height: 25),
                        Text('Представляем Chatify AI', textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: 26, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 30),
                        _buildFeature(
                          icon: SvgPicture.asset(ChatifyVectors.messageAdd, width: 23, height: 23, colorFilter: ColorFilter.mode(colorsController.getColor(colorsController.selectedColorScheme.value), BlendMode.srcIn)),
                          title: 'Соберите группу вместе',
                          description: 'Черпайте идеи для следующей встречи, создавайте забавные изображения или разрешайте споры.',
                          textColor: textColor,
                          secondaryColor: secondaryColor,
                          iconColor: linkColor,
                        ),
                        const SizedBox(height: 22),
                        _buildFeature(
                          icon: Icon(BootstrapIcons.lock_fill, size: 28, color: colorsController.getColor(colorsController.selectedColorScheme.value)),                          title: 'Личные сообщения остаются конфиденциальными',
                          description: 'Input Studios может использовать ваши сообщения ИИ для улучшения сервиса. Личные чаты не передаются Input Studios, недоступны для чтения и защищены сквозным шифрованием.',
                          textColor: textColor,
                          secondaryColor: secondaryColor,
                          iconColor: linkColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 15, bottom: 25),
                    RichText(
                      textAlign: TextAlign.start,
                      text: TextSpan(
                        style: TextStyle(color: secondaryColor, fontSize: 13, fontWeight: FontWeight.w400, height: 1.5),
                        children: [
                          TextSpan(text: 'Chatify AI — это дополнительный сервис. На Chatify AI распространяется действие ', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5)),
                          TextSpan(
                            text: 'Политики конфиденциальности',
                            style: TextStyle(color: linkColor, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                            recognizer: TapGestureRecognizer()..onTap = onTermsTap,
                          ),
                          TextSpan(text: ' Input Studios. Нажимая «Продолжить», вы соглашаетесь с ', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5)),
                          TextSpan(
                            text: 'Условиями использования',
                            style: TextStyle(color: linkColor, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                            recognizer: TapGestureRecognizer()..onTap = onPrivacyPolicyTap,
                          ),
                          TextSpan(text: ' Chatify AI. ', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5)),
                          TextSpan(
                            text: 'Подробнее',
                            style: TextStyle(color: linkColor, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                            recognizer: TapGestureRecognizer()..onTap = onPrivacyPolicyTap,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 30, bottom: 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: CustomScaleButton(
                          onPressed: () {
                            if (assistant == null) {
                              return;
                            }

                            onContinue?.call(assistant);

                            Navigator.of(sheetContext).pop();

                            Navigator.push(context, createPageRoute(AssistantAIChatScreen(assistant: assistant)));
                          },
                          label: Text('Продолжить', style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            side: BorderSide.none,
                            backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                            foregroundColor: ChatifyColors.black.withValues(alpha: 0.3),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildFeature({
  required Widget icon,
  required String title,
  required String description,
  required Color textColor,
  required Color secondaryColor,
  required Color iconColor,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SizedBox(width: 38, height: 38, child: icon),
      const SizedBox(width: 25),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: textColor, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w500)),
            const SizedBox(height: 5),
            Text(
              description,
              style: TextStyle(color: secondaryColor, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
            ),
          ],
        ),
      ),
    ],
  );
}
