import 'package:chatify/features/authentication/screens/add_account_screen.dart';
import 'package:chatify/features/authentication/screens/login_screen.dart';
import 'package:chatify/features/community/screens/communities_screen.dart';
import 'package:chatify/features/group/screens/new_group_screen.dart';
import 'package:chatify/features/updates/screens/updates_screen.dart';
import 'package:chatify/routes/routes.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import '../api/apis.dart';
import '../features/calls/screens/calls_screen.dart';
import '../features/chat/screens/files_screen.dart';
import '../features/chat/screens/send_audio_screen.dart';
import '../features/community/screens/community_chat_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/newsletter/screens/new_newsletter_screen.dart';
import '../features/personalization/screens/account/account_screen.dart';
import '../features/personalization/screens/chats/chats_screen.dart';
import '../features/personalization/screens/favorite/favorite_message_screen.dart';
import '../features/personalization/screens/help/support/support_screen.dart';
import '../features/personalization/screens/send/send_file_screen.dart';
import '../features/splash/screens/splash_screen.dart';

class AppRoutes {
  static final pages = [
    GetPage(name: ChatifyRoutes.splash, page: () => const SplashScreen(), transition: Transition.fade),
    GetPage(name: ChatifyRoutes.signIn, page: () => const LoginScreen()),
    GetPage(name: ChatifyRoutes.home, page: () => HomeScreen(user: APIs.me)),
    GetPage(name: ChatifyRoutes.addAccount, page: () => AddAccountScreen(isFromSplashScreen: true)),
    GetPage(name: ChatifyRoutes.support, page: () => SupportScreen(title: 'Поддержка')),
    GetPage(name: ChatifyRoutes.calls, page: () => CallsScreen(user: APIs.me)),
    GetPage(name: ChatifyRoutes.chat, page: () => ChatsScreen(user: APIs.me)),
    GetPage(name: ChatifyRoutes.community, page: () => CommunityChatScreen(user: APIs.me)),
    GetPage(name: ChatifyRoutes.communities, page: () => CommunitiesScreen(user: APIs.me)),
    GetPage(name: ChatifyRoutes.status, page: () => UpdatesScreen(user: APIs.me)),
    GetPage(name: ChatifyRoutes.newGroup, page: () => const NewGroupScreen(selectedUsers: [])),
    GetPage(name: ChatifyRoutes.newNewsletter, page: () => const NewNewsletterScreen(selectedUsers: [])),
    GetPage(name: ChatifyRoutes.favorite, page: () => const FavoriteMessageScreen()),
    GetPage(name: ChatifyRoutes.account, page: () => AccountScreen(user: APIs.me)),
    GetPage(name: ChatifyRoutes.sendFile, page: () => const SendFileScreen(fileToSend: '', linkToSend: '')),
    GetPage(name: ChatifyRoutes.audioFiles, page: () => const SendAudioScreen()),
    GetPage(
      name: ChatifyRoutes.files,
      page: () => FilesScreen(
        chatTarget: Get.arguments['chatTarget'],
        setUploading: Get.arguments['setUploading'],
        replyMessage: Get.arguments['replyMessage'],
        user: APIs.me,
      ),
    ),
  ];
}
