import 'package:chatify/core/services/android/installed_apps_service.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/features/updates/models/installed_app_model.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:getxify/getxify.dart';
import 'package:material_ui/material_ui.dart';

OverlayEntry showAppsOverlay(
  BuildContext context, {
  required LayerLink link,
  required ValueChanged<InstalledAppModel> onAppSelected,
  Offset offset = const Offset(-45, 15),
}) {
  late OverlayEntry overlay;

  overlay = OverlayEntry(
    builder: (_) {
      return AppsOverlay(
        link: link,
        offset: offset,
        onAppSelected: onAppSelected,
        onClose: () {
          if (overlay.mounted) {
            overlay.remove();
          }
        },
      );
    },
  );

  Overlay.of(context).insert(overlay);

  return overlay;
}

class AppsOverlay extends StatefulWidget {
  final LayerLink link;
  final Offset offset;
  final ValueChanged<InstalledAppModel> onAppSelected;
  final VoidCallback onClose;

  const AppsOverlay({
    super.key,
    required this.link,
    required this.onAppSelected,
    required this.onClose,
    this.offset = const Offset(-45, 15),
  });

  @override
  State<AppsOverlay> createState() => _AppsOverlayState();
}

class _AppsOverlayState extends State<AppsOverlay> {
  late Future<List<InstalledAppModel>> _appsFuture;

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  void _loadApps() {
    _appsFuture = InstalledAppsService.getAvailableApps();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.isDarkMode ? ChatifyColors.white : ChatifyColors.black;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: widget.onClose, child: const SizedBox.expand(),),),
        CompositedTransformFollower(
          link: widget.link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomLeft,
          followerAnchor: Alignment.topLeft,
          offset: widget.offset,
          child: Material(
            color: ChatifyColors.transparent,
            child: Container(
              width: 240,
              constraints: const BoxConstraints(maxHeight: 380),
              decoration: BoxDecoration(
                color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(blurRadius: 12, spreadRadius: 1, offset: const Offset(0, 4), color: ChatifyColors.black.withAlpha(40))],
              ),
              child: _buildContent(context, textColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, Color textColor) {
    return FutureBuilder<List<InstalledAppModel>>(
      future: _appsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoading(context);
        }

        if (snapshot.hasError) {
          return _buildMessage(context, 'Не удалось загрузить приложения', textColor);
        }

        final apps = snapshot.data ?? [];

        if (apps.isEmpty) {
          return _buildMessage(context, 'Приложения не найдены', textColor);
        }

        return ScrollConfiguration(
          behavior: const ScrollBehavior(),
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 7),
            itemCount: apps.length,
            itemBuilder: (context, index) {
              return _buildAppTile(context, apps[index], textColor);
            },
          ),
        );
      },
    );
  }

  Widget _buildLoading(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
      ),
    );
  }

  Widget _buildMessage(BuildContext context, String message, Color textColor) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Text(message, textAlign: TextAlign.center, style: TextStyle(color: textColor, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
      ),
    );
  }

  Widget _buildAppTile(BuildContext context, InstalledAppModel app, Color textColor) {
    return Material(
      color: ChatifyColors.transparent,
      child: InkWell(
        splashColor: ChatifyColors.transparent,
        highlightColor: context.isDarkMode ? ChatifyColors.steelGrey.withAlpha((0.3 * 255).toInt()) : ChatifyColors.grey,
        hoverColor: context.isDarkMode ? ChatifyColors.lightSoftNight.withAlpha((0.3 * 255).toInt()) : ChatifyColors.steelGrey,
        onTap: () {
          widget.onAppSelected(app);
          widget.onClose();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.lightGrey, borderRadius: BorderRadius.circular(9)),
                clipBehavior: Clip.antiAlias,
                child: Image.memory(
                  app.icon,
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) {
                    return Icon(Icons.apps, size: 22, color: textColor);
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  app.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: textColor, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
