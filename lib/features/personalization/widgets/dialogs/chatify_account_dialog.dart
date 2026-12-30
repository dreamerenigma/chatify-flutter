import 'package:chatify/features/authentication/widgets/buttons/custom_radio_button.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/generated/l10n/l10n.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

void showChatifyAccountDialog(BuildContext context) {
  final accounts = ['jarekismail@gmail.com'];
  String selectedAccount = accounts.first;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 25, right: 20),
                      child: Text('Выберите аккаунт', style: TextStyle(fontSize: ChatifySizes.fontSizeXl, fontWeight: FontWeight.w400)),
                    ),
                    const SizedBox(height: 8),
                    ...accounts.map((email) => CustomRadioButton(
                      title: email,
                      value: email,
                      imagePath: '',
                      groupValue: selectedAccount,
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(() {
                          selectedAccount = value;
                        });
                      },
                      fontSize: ChatifySizes.fontSizeSm,
                      radioTextSpacing: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                    )),
                    CustomRadioButton(
                      title: 'Добавить аккаунт',
                      value: 'add_account',
                      imagePath: '',
                      groupValue: selectedAccount,
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          selectedAccount = value;
                        });
                      },
                      fontSize: ChatifySizes.fontSizeSm,
                      radioTextSpacing: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                    ),
                    const SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                              backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Text(S.of(context).cancel, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          ),
                          SizedBox(width: 10),
                          TextButton(
                            onPressed: () {
                              if (selectedAccount == 'add_account') {
                                return;
                              }

                              Navigator.of(context).pop(selectedAccount);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                              backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Text('Подтвердить', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      );
    },
  );
}
