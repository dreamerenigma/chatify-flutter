import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/platforms/platform_utils.dart';
import '../../personalization/screens/send/send_file_screen.dart';
import '../../authentication/screens/add_account_screen.dart';
import '../../home/screens/home_screen.dart';
import 'package:chatify/api/apis.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  StreamSubscription<List<SharedMediaFile>>? _sharingSubscription;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: ChatifyColors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: ChatifyColors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initializeApp();
    });
  }

  @override
  void dispose() {
    _sharingSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    final minimumSplashTime = Future.delayed(const Duration(seconds: 2));

    if (kIsWeb || Platform.isWindows) {
      await minimumSplashTime;

      if (!mounted) return;

      await _navigateToNextScreen();
      return;
    }

    if (!Platform.isAndroid && !Platform.isIOS) {
      await minimumSplashTime;

      if (!mounted) return;

      await _navigateToNextScreen();
      return;
    }

    _sharingSubscription = ReceiveSharingIntent.instance.getMediaStream().listen(
      (value) {
        if (value.isEmpty || !mounted) return;

        _navigateToSendFileScreen(value.first.path);
      },
      onError: (Object error) {
        debugPrint('SHARING STREAM ERROR: $error');
      },
    );

    try {
      final sharedFiles = await ReceiveSharingIntent.instance.getInitialMedia();

      await minimumSplashTime;

      if (!mounted) return;

      debugPrint('INITIAL SHARED FILES: ${sharedFiles.length}');

      if (sharedFiles.isNotEmpty) {
        debugPrint('INITIAL SHARED PATH: ${sharedFiles.first.path}');

        await _navigateToSendFileScreen(sharedFiles.first.path);
        await ReceiveSharingIntent.instance.reset();
      } else {
        await _navigateToNextScreen();
      }
    } catch (e, stackTrace) {
      debugPrint('INITIAL SHARING ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      await minimumSplashTime;

      if (mounted) {
        await _navigateToNextScreen();
      }
    }
  }

  Future<void> _navigateToSendFileScreen(String path) async {
    if (_isNavigating || !mounted) return;

    if (path.trim().isEmpty) {
      debugPrint('SHARED FILE PATH IS EMPTY');
      return;
    }

    _isNavigating = true;

    debugPrint('OPENING SendFileScreen: $path');

    try {
      await Get.offAll(() => SendFileScreen(fileToSend: path, linkToSend: ''));
    } catch (e, stackTrace) {
      _isNavigating = false;

      debugPrint('SEND FILE NAVIGATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _navigateToNextScreen() async {
    if (_isNavigating || !mounted) return;

    _isNavigating = true;

    if (APIs.auth.currentUser != null) {
      await APIs.getSelfInfo();

      if (!mounted) return;

      Get.off(() => HomeScreen(user: APIs.me));
    } else {
      Get.off(() => const AddAccountScreen(isFromSplashScreen: true, showBackButton: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final logoAsset = context.isDarkMode ? ChatifyVectors.appLogoLight : ChatifyVectors.appLogoDark;

    return Scaffold(
      backgroundColor: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.grey.withAlpha((0.7 * 255).toInt()),
      body: Stack(
        children: [
          if (isWebOrWindows)
            Center(child: SvgPicture.asset(logoAsset, width: mq.size.width * .15))
          else
            Positioned(top: mq.size.height * 0.35, left: 0, right: 0, child: Center(child: SvgPicture.asset(logoAsset, width: mq.size.width * .5, height: mq.size.width * .5))),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewPadding.bottom + ChatifySizes.defaultSpace),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(S.of(context).createIn, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey)),
                  SizedBox(height: 8),
                  Image.asset(ChatifyImages.logoIS, width: 150),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
