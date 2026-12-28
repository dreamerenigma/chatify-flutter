import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatify/api/apis.dart';
import 'package:chatify/core/services/authentication/account_manager.dart';
import 'package:chatify/features/home/screens/home_screen.dart';
import 'package:chatify/features/welcome/screen/empty_screen.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../routes/custom_page_route.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/popups/dialogs.dart';
import '../widget/press_scale_widget.dart';
import 'light_dialog.dart';

void showAddUserBottomSheet(BuildContext context, String userImage, String userName, String phoneNumber) {
  final pageContext = context;
  final accountsFuture = AccountManager.instance.getAccounts();
  final profileImageFuture = userImage.trim().isEmpty ? Future<String?>.value(null) : APIs.getMediaUrl(userImage);

  showModalBottomSheet(
    context: context,
    backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    isScrollControlled: true,
    showDragHandle: false,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 14),
        Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: ChatifyColors.lightSoftNight, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 25),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Добавьте ещё один аккаунт Chatify, чтобы легко переключаться между аккаунтами.', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ),
        ),
        const SizedBox(height: 5),
        FutureBuilder<List<ChatifyAccount>>(
          future: accountsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
            }

            if (snapshot.hasError) {
              return Padding(padding: const EdgeInsets.all(20), child: Text('Не удалось загрузить аккаунты: ${snapshot.error}'));
            }

            final accounts = snapshot.data ?? [];

            log('========== LOADED CHATIFY ACCOUNTS ==========');
            log('COUNT: ${accounts.length}');

            for (final account in accounts) {
              log('UID: ${account.uid}');
              log('EMAIL: ${account.email}');
              log('NAME: ${account.displayName}');
              log('APP: ${account.appName}');
            }

            log('==============================================');

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey),
                    ),
                    child: Column(
                      children: [
                        PressScale(
                          scale: 0.99,
                          onTap: () {},
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                            child: Row(
                              children: [
                                FutureBuilder<String?>(
                                  future: profileImageFuture,
                                  builder: (context, snapshot) {
                                    final imageUrl = snapshot.data;

                                    if (snapshot.connectionState == ConnectionState.waiting) {
                                      return CircleAvatar(
                                        radius: 20,
                                        backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                        child: const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                                      );
                                    }

                                    if (snapshot.hasError || imageUrl == null || imageUrl.isEmpty) {
                                      return CircleAvatar(
                                        radius: 20,
                                        backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                        child: SvgPicture.asset(ChatifyVectors.profile, width: 40, height: 40),
                                      );
                                    }

                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(50),
                                      child: CachedNetworkImage(
                                        width: 40,
                                        height: 40,
                                        imageUrl: imageUrl,
                                        fit: BoxFit.cover,
                                        errorWidget: (context, url, error) {
                                          return CircleAvatar(
                                            backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                            child: SvgPicture.asset(ChatifyVectors.profile, width: 40, height: 40),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(userName, style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                      Text(phoneNumber, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400)),
                                    ],
                                  ),
                                ),
                                SvgPicture.asset(
                                  ChatifyVectors.checkCircleFilled,
                                  width: 26,
                                  height: 26,
                                  colorFilter: ColorFilter.mode(colorsController.getColor(colorsController.selectedColorScheme.value), BlendMode.srcIn),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (accounts.isNotEmpty) ...[
                          Column(
                            children: [
                              for (int i = 0; i < accounts.length; i++) ...[
                                PressScale(
                                  scale: 0.99,
                                  onTap: () async {
                                    final selectedAccount = accounts[i];

                                    try {
                                      Navigator.pop(context);

                                      await Future.delayed(const Duration(milliseconds: 150));
                                      await Dialogs.showCustomDialog(context: pageContext, message: S.of(pageContext).loading, duration: const Duration(seconds: 30));

                                      if (!pageContext.mounted) return;

                                      await AccountManager.instance.switchAccount(selectedAccount);

                                      if (!pageContext.mounted) return;

                                      Navigator.of(pageContext).pop();

                                      Get.offAll(() => HomeScreen(user: APIs.me),
                                      );
                                    } catch (e, stackTrace) {
                                      log('ACCOUNT SWITCH ERROR: $e');
                                      log('ACCOUNT SWITCH STACK: $stackTrace');

                                      if (pageContext.mounted) {
                                        Navigator.of(pageContext).pop();

                                        Get.snackbar('Ошибка переключения', 'Не удалось переключить аккаунт.');
                                      }
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(50),
                                          child: CachedNetworkImage(
                                            width: 40,
                                            height: 40,
                                            imageUrl: accounts[i].photoUrl,
                                            fit: BoxFit.cover,
                                            errorWidget: (context, url, error) =>
                                              CircleAvatar(
                                                backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                                                child: SvgPicture.asset(ChatifyVectors.profile, width: 40, height: 40),
                                              ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                accounts[i].displayName.isNotEmpty ? accounts[i].displayName : 'Аккаунт Chatify',
                                                style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                                              ),
                                              Text(accounts[i].email, style: TextStyle(fontSize: 13, color: ChatifyColors.darkGrey, fontWeight: FontWeight.w400)),
                                            ],
                                          ),
                                        ),
                                        Icon(Icons.circle_outlined, size: 25, color: ChatifyColors.steelGrey),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                        PressScale(
                          scale: 0.99,
                          onTap: () async {
                            Navigator.pop(context);

                            await Future.delayed(const Duration(milliseconds: 150));

                            if (!pageContext.mounted) return;

                            await Dialogs.showCustomDialog(context: pageContext, message: S.of(pageContext).loading, duration: const Duration(seconds: 2));

                            if (!pageContext.mounted) return;

                            Navigator.of(pageContext).push(createPageRoute(const EmptyScreen()));
                          },
                          child: Material(
                            color: ChatifyColors.transparent,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 22,
                                    backgroundColor: ChatifyColors.cardColor,
                                    child: Icon(Icons.add_rounded, size: 27, color: ChatifyColors.white),
                                  ),
                                  const SizedBox(width: 14),
                                  Text('Добавить аккаунт Chatify', style: TextStyle(fontSize: ChatifySizes.fontSizeMd)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 5),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Другие профили', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey, width: 1)),
            child:PressScale(
              scale: 0.99,
              onTap: () async {
                Navigator.pop(context);
              },
              child: Material(
                color: ChatifyColors.transparent,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                  child: Row(
                    children: [
                      const CircleAvatar(radius: 22, backgroundColor: ChatifyColors.cardColor, child: Icon(Icons.add_rounded, size: 27, color: ChatifyColors.white)),
                      const SizedBox(width: 14),
                      Text('Добавить ВКонтакте', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
