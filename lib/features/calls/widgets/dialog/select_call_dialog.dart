import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../screens/create_link_call_screen.dart';

void showSelectCallDialog(BuildContext context, String title, String initialCallType, ValueChanged<String> onSelected) {
  final CallTypeController callTypeController = Get.put(CallTypeController());

  callTypeController.updateCallType(initialCallType);

  Get.defaultDialog(
    title: title,
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    titleStyle: TextStyle(fontSize: ChatifySizes.fontSizeMg, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.black),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Obx(() => RadioGroup<String>(
          groupValue: callTypeController.selectedCallType.value,
          onChanged: (value) {
            if (value != null) {
              callTypeController.updateCallType(value);
              onSelected(value);
              Get.back();
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text(S.of(context).video, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black)),
                value: 'Видео',
                activeColor: ChatifyColors.blue,
              ),
              RadioListTile<String>(
                title: Text(S.of(context).audio, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black)),
                value: 'Аудио',
                activeColor: ChatifyColors.blue,
              ),
            ],
          ),
        )),
      ],
    ),
  );
}

