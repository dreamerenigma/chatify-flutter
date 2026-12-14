import 'package:getxify/getxify.dart';
import '../../../../utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../utils/constants/app_images.dart';

void showCenterAccountsBottomDialog(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    builder: (context) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(icon: const Icon(Icons.close_rounded, size: 25), onPressed: () => Navigator.pop(context)),
                      Image.asset(ChatifyImages.logoIS, height: 18),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

