import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import '../../core/enums/snack_bar_position_type.dart';
import '../../features/personalization/widgets/dialogs/light_dialog.dart';
import '../constants/app_colors.dart';
import 'animated_snackbar.dart';

class Dialogs {
  static void showSnackbar(BuildContext context, String msg, {double? fontSize, EdgeInsets? margin, EdgeInsets? padding}) {
    fontSize ??= ChatifySizes.fontSizeSm;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, textAlign: TextAlign.center, style: TextStyle(color: ChatifyColors.white, fontSize: fontSize)),
        backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.8 * 255).toInt()),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }

  static void showSnackbarMargin(BuildContext context, String msg, {EdgeInsetsGeometry? margin, double? fontSize}) {
    margin ??= const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    fontSize ??= ChatifySizes.fontSizeSm;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, textAlign: TextAlign.center, style: TextStyle(color: ChatifyColors.black, fontSize: fontSize, fontWeight: FontWeight.w400)),
        backgroundColor: ChatifyColors.blue.withAlpha((0.8 * 255).toInt()),
        behavior: SnackBarBehavior.floating,
        margin: margin,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static Future<void> showProgressBar(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Center(
            child: SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
            ),
          ),
        );
      },
    );
  }

  static void showProgressBarDialog(
    BuildContext context, {
    required String title,
    String? message,
    bool verticalLayout = false,
    double maxWidth = 300,
    double maxHeight = 200,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        final color = colorsController.getColor(colorsController.selectedColorScheme.value);

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), offset: const Offset(-4, 5), blurRadius: 12, spreadRadius: 1)],
          ),
          child: AlertDialog(
            elevation: 0,
            backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            content: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
              child: message == null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 38, height: 38, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(color), strokeWidth: 3)),
                      const SizedBox(width: 16),
                      Flexible(child: Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
                    ],
                  )
                : verticalLayout
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400), textAlign: TextAlign.left),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(width: 38, height: 38, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(color))),
                              const SizedBox(width: 22),
                              Flexible(
                                child: Text(message, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400), textAlign: TextAlign.left),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(width: 8),
                          SizedBox(width: 38, height: 38, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(color), strokeWidth: 3)),
                          const SizedBox(width: 30),
                          Expanded(
                            child: Text(
                              message,
                              style: TextStyle(color: ChatifyColors.borderPrimary, fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400), overflow: TextOverflow.ellipsis, textAlign: TextAlign.left,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  static void hideProgressBar() {
    Get.back();
  }

  static Future<void> showCustomDialog({
    required BuildContext context,
    required String message,
    required Duration duration,
    bool isTransparent = false,
    double? dialogWidth,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        Future.delayed(duration, () {
          Navigator.of(dialogContext, rootNavigator: true).pop();
        });

        return isTransparent
          ? Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 16),
              backgroundColor: ChatifyColors.transparent,
              child: Container(
                width: dialogWidth ?? 310,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: dialogContext.isDarkMode ? ChatifyColors.black.withAlpha((0.8 * 255).toInt()) : ChatifyColors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _buildDialogContent(dialogContext, message),
              ),
            )
          : AlertDialog(
              backgroundColor: dialogContext.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              content: _buildDialogContent(dialogContext, message),
            );
      },
    );
  }

  static Widget _buildDialogContent(BuildContext context, String message) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value))),
        const SizedBox(width: 30),
        Flexible(
          child: Text(
            message,
            style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: ChatifySizes.fontSizeSm),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
      ],
    );
  }
}

class CustomSnackBar {
  static Future<void> showAnimatedSnackBar(BuildContext context, String message) async {
    OverlayState? overlayState = Overlay.of(context);
    OverlayEntry overlayEntry;

    GlobalKey<AnimatedSnackBarState> snackBarKey = GlobalKey<AnimatedSnackBarState>();

    overlayEntry = OverlayEntry(
      builder: (context) {
        double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

        return Positioned(
          bottom: keyboardHeight > 0 ? keyboardHeight + 12 : 12,
          left: 16,
          right: 16,
          child: AnimatedSnackBar(key: snackBarKey, message: message),
        );
      },
    );

    overlayState.insert(overlayEntry);

    await Future.delayed(const Duration(seconds: 4));

    if (snackBarKey.currentState != null) {
      await snackBarKey.currentState!.hideSnackBar();
    }
    overlayEntry.remove();
  }
}

class CustomIconSnackBar {
  static bool _isSnackBarVisible = false;

  static Future<void> showAnimatedSnackBar(
    BuildContext context,
    String message, {
    Widget? icon,
    Color? iconColor,
    SnackBarPositionType position = SnackBarPositionType.top,
    double offset = 40,
  }) async {
    if (_isSnackBarVisible) return;

    final overlayState = Overlay.of(context);
    final snackBarKey = GlobalKey<AnimatedSnackBarState>();

    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) {
        final topPadding = MediaQuery.of(context).padding.top;

        return Positioned(
          top: position == SnackBarPositionType.top ? topPadding + kToolbarHeight + offset : null,
          bottom: position == SnackBarPositionType.bottom ? offset : null,
          left: 16,
          right: 16,
          child: AnimatedSnackBar(key: snackBarKey, message: message, icon: icon, iconColor: iconColor, position: position),
        );
      },
    );

    overlayState.insert(overlayEntry);
    _isSnackBarVisible = true;

    await Future.delayed(const Duration(seconds: 4));

    if (snackBarKey.currentState != null) {
      await snackBarKey.currentState!.hideSnackBar();
    }

    overlayEntry.remove();
    _isSnackBarVisible = false;
  }
}

