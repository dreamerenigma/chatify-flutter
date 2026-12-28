import 'package:chatify/features/authentication/widgets/buttons/custom_radio_button.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter/gestures.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class KeyUsernameScreen extends StatefulWidget {
  const KeyUsernameScreen({super.key});

  @override
  State<KeyUsernameScreen> createState() => _KeyUsernameScreenState();
}

class _KeyUsernameScreenState extends State<KeyUsernameScreen> {
  String selectedCallType = 'Все';

  void onCallTypeSelected(String value) {
    setState(() {
      selectedCallType = value;
    });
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
            titleSpacing: 0,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: Text('Ключ имени пользователя', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
          ),
        ),
      ),
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Кто может связаться со мной по имени пользователя',
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                  ),
                ),
                const SizedBox(height: 5),
                CustomRadioButton(
                  title: 'Все',
                  imagePath: '',
                  value: 'Все',
                  groupValue: selectedCallType,
                  onChanged: (value) {
                    onCallTypeSelected(value!);
                  },
                  fontSize: ChatifySizes.fontSizeMd,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                ),
                CustomRadioButton(
                  title: 'Люди, которые знают мой ключ',
                  imagePath: '',
                  value: 'Люди, которые знают мой ключ',
                  groupValue: selectedCallType,
                  onChanged: (value) {
                    onCallTypeSelected(value!);
                  },
                  fontSize: ChatifySizes.fontSizeMd,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                ),
                const SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                      children: [
                        const TextSpan(text: 'Контакты, пользователи, которые знают ваш номер телефона, и люди, с которыми вы уже общаетесь, не потребуют ввода ключа. '),
                        TextSpan(
                          text: 'Подробнее',
                          style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontWeight: FontWeight.w400),
                          recognizer: TapGestureRecognizer()..onTap = () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
