import 'dart:developer';
import 'dart:math' hide log;
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:camera/camera.dart';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../api/apis.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/popups/dialogs.dart';
import '../../../calls/widgets/popups/items/app_popup_menu_item.dart';
import '../../../chat/models/user_model.dart';
import '../../../utils/widgets/widgets/qr_code.dart';
import '../../widgets/dialogs/light_dialog.dart';
import 'gallery_screen.dart';

class QrCodeScreen extends StatefulWidget {
  final UserModel user;
  final int initialIndex;

  const QrCodeScreen({super.key, required this.user, this.initialIndex = 0});

  @override
  State<QrCodeScreen> createState() => _QrCodeScreenState();
}

class _QrCodeScreenState extends State<QrCodeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String shareId;
  late String shareLink;
  CameraController? _cameraController;
  bool _isFlashOn = false;
  bool isLoadingProfileImage = false;
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _generateQrCode();
    _initializeCamera();
    _loadProfileImage();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialIndex);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _generateQrCode() {
    shareId = _generateUniqueId();
    shareLink = 'Добавьте меня в список контактов Chatify. https://chat.chatify.ru/qr/$shareId';
  }

  void _toggleFlash() {
    setState(() {
      _isFlashOn = !_isFlashOn;
    });
    _cameraController?.setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    _cameraController = CameraController(cameras.first, ResolutionPreset.high);
    await _cameraController!.initialize();
    setState(() {});
  }

  Future<void> _loadProfileImage() async {
    final imagePath = widget.user.image.trim();

    if (imagePath.isEmpty) {
      return;
    }

    if (mounted) {
      setState(() {
        isLoadingProfileImage = true;
      });
    }

    try {
      final url = await APIs.getMediaUrl(imagePath);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = url;
        isLoadingProfileImage = false;
      });
    } catch (e, stackTrace) {
      log('PROFILE IMAGE URL ERROR: $e', stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _profileImageUrl = null;
        isLoadingProfileImage = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Text(S.of(context).qrCode, style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
          actions: _tabController.index == 0
            ? <Widget>[
              IconButton(
                icon: const Icon(Icons.share_outlined),
                onPressed: () {
                  Dialogs.showCustomDialog(context: context, message: S.of(context).pleaseWait, duration: const Duration(seconds: 1));
                  Future.delayed(const Duration(milliseconds: 200), () {
                    Navigator.pop(context);
                    SharePlus.instance.share(ShareParams(text: shareLink));
                  });
                },
              ),
              TooltipTheme(
                data: TooltipThemeData(decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, borderRadius: BorderRadius.circular(8))),
                child: Theme(
                  data: Theme.of(context).copyWith(splashColor: ChatifyColors.darkerGrey, highlightColor: ChatifyColors.darkerGrey, hoverColor: ChatifyColors.darkerGrey),
                  child: PopupMenuButton<int>(
                    tooltip: S.of(context).more,
                    position: PopupMenuPosition.under,
                    offset: const Offset(-8, 0),
                    menuPadding: EdgeInsets.symmetric(vertical: 4),
                    constraints: const BoxConstraints(minWidth: 0, maxWidth: 250),
                    icon: const Icon(Icons.more_vert),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    color: context.isDarkMode ? ChatifyColors.deepNight : ChatifyColors.white,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.pressed)) {
                          return context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.lightGrey;
                        }
                        return ChatifyColors.transparent;
                      }),
                      shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      overlayColor: WidgetStateProperty.all(ChatifyColors.softNight.withAlpha((0.1 * 255).toInt())),
                    ),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 1,
                        child: AppPopupMenuItem(
                          text: S.of(context).resetQrCode,
                          onTap: () {
                            Navigator.pop(context);
                            _showResetDialog();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ]
          : null,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48.0),
              child: TabBar(
                controller: _tabController,
                indicatorColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                labelColor: ChatifyColors.white,
                splashFactory: NoSplash.splashFactory,
                unselectedLabelColor: ChatifyColors.darkGrey.withValues(alpha: 0.7),
                indicatorSize: TabBarIndicatorSize.tab,
                overlayColor: WidgetStateProperty.all(ChatifyColors.softNight),
                dividerColor: ChatifyColors.transparent,
                tabs: [
                  Tab(text: S.of(context).myCode),
                  Tab(text: S.of(context).scanCode),
                ],
              ),
            ),
          ),
        body: ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildQrCodeTab(),
              _buildCameraView(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQrCodeTab() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            width: 350,
            decoration: BoxDecoration(color: ChatifyColors.blackGrey, borderRadius: BorderRadius.circular(12)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 90, bottom: 30),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: ChatifyQrCode(
                              data: shareLink,
                              size: 180,
                              backgroundColor: ChatifyColors.white,
                              foregroundColor: ChatifyColors.black,
                            ),
                          ),
                          SvgPicture.asset(ChatifyVectors.logo, height: 35),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -35,
                      left: 0,
                      right: 0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 25,
                            backgroundColor: ChatifyColors.transparent,
                            child: CircleAvatar(
                              radius: 24,
                              backgroundColor: ChatifyColors.transparent,
                              child: _profileImageUrl != null && _profileImageUrl!.isNotEmpty
                                ? CircleAvatar(radius: 24, backgroundImage: NetworkImage(_profileImageUrl!), backgroundColor: ChatifyColors.darkerGrey)
                                : SvgPicture.asset(ChatifyVectors.profile, height: 40, width: 40),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(widget.user.name, style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 17, fontWeight: FontWeight.w400)),
                          Text(S.of(context).contactApp, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400, height: 1.2)),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(S.of(context).yourQrCodePrivateContacts, textAlign: TextAlign.center, style: TextStyle(color: ChatifyColors.darkGrey, fontSize: 14)),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.of(context).resetQrCode),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: Text(
            S.of(context).previousQrCodeLongerValid,
            style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.blackGrey, fontSize: ChatifySizes.fontSizeMd),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(
                foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(
                S.of(context).save,
                style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _generateQrCode();
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: colorsController.getColor(colorsController.selectedColorScheme.value),
                backgroundColor: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text(
                S.of(context).reset,
                style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCameraView() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value))));
    }

    return Stack(
      children: [
        Positioned.fill(
          child: CameraPreview(_cameraController!),
        ),
        Positioned.fill(
          child: ClipPath(clipper: QRScannerClipper(), child: Container(color: ChatifyColors.black.withAlpha((0.5 * 255).toInt()))),
        ),
        Positioned(
          top: MediaQuery.of(context).size.height * 0.6,
          left: 0,
          right: 0,
          child: Center(
            child: Text(S.of(context).scanAppQrCode,style: TextStyle(color: ChatifyColors.white, fontSize: 13, fontWeight: FontWeight.w400)),
          ),
        ),
        Positioned(
          left: 16,
          bottom: 16,
          child: IconButton(
            icon: const Icon(BootstrapIcons.images, color: ChatifyColors.white),
            onPressed: () {
              Navigator.push(context, createPageRoute(GalleryScreen(title: 'Недавние')));
            },
          ),
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: IconButton(
            icon: Icon(_isFlashOn ? Icons.flash_on_outlined : Icons.flash_off_outlined, color: ChatifyColors.white),
            onPressed: _toggleFlash,
          ),
        ),
      ],
    );
  }
}

String _generateUniqueId({int length = 16}) {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  Random random = Random();

  return List.generate(length, (index) => chars[random.nextInt(chars.length)]).join();
}

class QRScannerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double cutoutSize = 250.0;
    double cornerRadius = 24.0;

    double left = (size.width - cutoutSize) / 2;
    double top = (size.height - cutoutSize) / 2;

    Path path = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, top, cutoutSize, cutoutSize), Radius.circular(cornerRadius)));

    return Path.combine(PathOperation.difference, Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)), path);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

