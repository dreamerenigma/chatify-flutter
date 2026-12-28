import 'dart:developer';
import 'package:camera/camera.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/updates/widgets/images/camera_screen.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class CameraPreviewTile extends StatefulWidget {
  final UserModel user;

  const CameraPreviewTile({
    super.key,
    required this.user,
  });

  @override
  State<CameraPreviewTile> createState() => _CameraPreviewTileState();
}

class _CameraPreviewTileState extends State<CameraPreviewTile> with WidgetsBindingObserver {
  CameraController? _controller;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
        return;
      }

      final camera = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
      final controller = CameraController(camera, ResolutionPreset.low, enableAudio: false);

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      log('Camera initialization error: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    _controller = null;

    if (controller != null) {
      await controller.dispose();
    }
  }

  Future<void> _openCamera() async {
    await _disposeCamera();

    if (!mounted) return;

    await Navigator.push(context, createPageRoute(CameraScreen(chatTarget: widget.user)));

    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    await _initializeCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _disposeCamera();
    } else if (state == AppLifecycleState.resumed) {
      if (_controller == null && mounted) {
        setState(() {
          _isLoading = true;
          _hasError = false;
        });

        _initializeCamera();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
        onTap: _openCamera,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (controller != null && controller.value.isInitialized)
              ClipRect(child: CameraPreview(controller))
            else
              Container(color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.lightGrey),
            if (_isLoading)
              Center(
                child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value,)), strokeWidth: 3),
              )
            else
              Center(child: Icon(Icons.camera_alt_outlined, size: 30, color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black)),
          ],
        ),
      ),
    );
  }
}
