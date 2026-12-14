import 'dart:io';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../features/personalization/widgets/dialogs/light_dialog.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

class AppLoaders {
  static void hideSnackBar() => ScaffoldMessenger.of(Get.context!).hideCurrentSnackBar();

  static void customToast({required BuildContext context, required String message, double? width}) {
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(
        elevation: 0,
        width: width,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        backgroundColor: ChatifyColors.transparent,
        content: Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.9 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.9 * 255).toInt()),
          ),
          child: Center(child: Text(message, style: Theme.of(Get.context!).textTheme.labelLarge)),
        ),
      ),
    );
  }

  static void successSnackbar({String? title, String message = '', int duration = 3, double? width, IconData icon = Icons.check}) {
    SnackPosition position = SnackPosition.bottom;
    EdgeInsets margin = const EdgeInsets.all(10);

    if (!kIsWeb) {
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        position = SnackPosition.top;
      }
    }

    if (position == SnackPosition.top) {
      margin = const EdgeInsets.only(top: 140);
    }

    Get.snackbar(
      '',
      '',
      snackStyle: SnackStyle.floating,
      maxWidth: width,
      isDismissible: true,
      backgroundColor: ChatifyColors.primary,
      duration: Duration(seconds: duration),
      margin: margin,
      snackPosition: position,
      titleText: const SizedBox.shrink(),
      messageText: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: ChatifyColors.white, size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title != null && title.isNotEmpty ? '$title: $message' : message,
              style: TextStyle(color: ChatifyColors.white, fontSize: ChatifySizes.fontSizeMd),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  static void successClipBoard({required String title, String message = '', int duration = 3}) {
    Get.snackbar(
      title,
      message,
      isDismissible: true,
      shouldIconPulse: true,
      colorText: ChatifyColors.white,
      backgroundColor: ChatifyColors.primary,
      snackPosition: SnackPosition.bottom,
      duration: Duration(seconds: duration),
      margin: const EdgeInsets.all(10),
      icon: Icon(BootstrapIcons.clipboard2, color: ChatifyColors.white),
    );
  }

  static void warningSnackBar({required String title, String message = ''}) {
    Get.snackbar(
      title,
      message,
      isDismissible: true,
      shouldIconPulse: true,
      colorText: ChatifyColors.white,
      backgroundColor: ChatifyColors.orange,
      snackPosition: SnackPosition.bottom,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(20),
      icon: const Icon(Icons.warning, color: ChatifyColors.white),
    );
  }

  static void errorSnackBar({String? title, String message = ''}) {
    Get.snackbar(
      title ?? "",
      message,
      isDismissible: true,
      shouldIconPulse: true,
      colorText: ChatifyColors.white,
      backgroundColor: ChatifyColors.red,
      snackPosition: SnackPosition.bottom,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(20),
      icon: const Icon(Icons.warning, color: ChatifyColors.white),
    );
  }

  static Widget buildLoadingIndicator() {
    return Center(
      child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value))),
    );
  }
}

