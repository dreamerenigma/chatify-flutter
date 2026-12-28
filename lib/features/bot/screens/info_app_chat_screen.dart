import 'package:chatify/common/widgets/messages/info_message.dart';
import 'package:chatify/features/bot/widgets/lists/info_app_messages_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:getxify/getxify.dart';
import 'package:provider/provider.dart';
import '../../../api/apis.dart';
import '../../../provider/wallpaper_provider.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../models/info_app_model.dart';
import '../widgets/bars/bot_app_bar.dart';
import '../widgets/dialogs/support_chat_bottom_sheet_dialog.dart';
import '../widgets/widget/chat_date_badge_widget.dart';

class InfoAppChatScreen extends StatelessWidget {
  final InfoAppModel infoApp;
  final String? initialMessageId;
  final ValueChanged<int>? onNavigateToTab;

  const InfoAppChatScreen({
    super.key,
    required this.infoApp,
    this.initialMessageId,
    this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BotAppBar(infoApp: infoApp, user: APIs.me),
      body: _buildBodySection(context),
    );
  }

  Widget _buildBodySection(BuildContext context) {
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: Stack(
        children: [
          Consumer<WallpaperProvider>(
            builder: (context, wallpaperProvider, child) {
              final backgroundImage = wallpaperProvider.getBackgroundImage(infoApp.id, defaultImage: context.isDarkMode ? ChatifyImages.wallpaperDarkV3 : ChatifyImages.chatBackgroundLight);

              return Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage(backgroundImage), fit: BoxFit.cover)));
            },
          ),
          ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 53),
                  Center(child: _buildOfficialInfoMessage(context)),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InfoAppMessagesList(infoChatId: infoApp.id,initialMessageId: initialMessageId, onNavigateToTab: onNavigateToTab),
                  ),
                ],
              ),
            ),
          ),
          Positioned(top: 2, left: 0, right: 0, child: Center(child: ChatDateBadgeWidget(date: infoApp.createdAt))),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: context.isDarkMode ? ChatifyColors.nightGrey : ChatifyColors.lightGrey,
                border: Border(top: BorderSide(color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey)),
              ),
              child: Center(
                child: Text(
                  'Отправлять сообщения может только Chatify',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfficialInfoMessage(BuildContext context) {
    return InfoMessage(
      title: 'Это официальный аккаунт Chatify.',
      description: 'Нажмите, чтобы узнать подробнее.',
      onTap: () => showSupportChatBottomSheetDialog(context),
    );
  }
}
