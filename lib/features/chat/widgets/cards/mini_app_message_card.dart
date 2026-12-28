
import 'package:chatify/api/mini_app_api.dart';
import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/features/mini_apps/models/mini_apps_model.dart';
import 'package:chatify/features/utils/widgets/dividers/custom_divider.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class MiniAppMessageCard extends StatefulWidget {
  final MessageModel message;
  final bool isSender;
  final VoidCallback? onAccept;

  const MiniAppMessageCard({
    super.key,
    required this.message,
    required this.isSender,
    this.onAccept,
  });

  @override
  State<MiniAppMessageCard> createState() => _MiniAppMessageCardState();
}

class _MiniAppMessageCardState extends State<MiniAppMessageCard> {
  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return widget.isSender ? 'Ожидает ответа' : 'Вас пригласили в мини-приложение';
      case 'active':
        return widget.isSender ? 'Приглашение принято' : 'Вы присоединились к приложению';
      case 'finished':
        return 'Мини-приложение завершено';
      case 'cancelled':
        return 'Приглашение отменено';
      case 'expired':
        return 'Срок приглашения истёк';
      default:
        return 'Неизвестный статус';
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty_rounded;
      case 'active':
        return Icons.check_circle_outline_rounded;
      case 'finished':
        return Icons.task_alt_rounded;
      case 'cancelled':
        return Icons.cancel_outlined;
      case 'expired':
        return Icons.timer_off_outlined;
      default:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final miniAppId = widget.message.miniAppId;
    final instanceId = widget.message.miniAppInstanceId;

    if (miniAppId == null || miniAppId.isEmpty || instanceId == null || instanceId.isEmpty) {
      return _buildErrorCard();
    }

    return FutureBuilder<MiniAppsModel?>(
      future: MiniAppApi.getMiniAppById(miniAppId),
      builder: (context, appSnapshot) {
        if (appSnapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard();
        }

        if (appSnapshot.hasError || !appSnapshot.hasData || appSnapshot.data == null) {
          return _buildErrorCard();
        }

        final app = appSnapshot.data!;

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: MiniAppApi.watchMiniAppInstance(instanceId),
          builder: (context, instanceSnapshot) {
            if (instanceSnapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingCard();
            }

            if (instanceSnapshot.hasError || !instanceSnapshot.hasData || !instanceSnapshot.data!.exists) {
              return _buildErrorCard();
            }

            final instanceData = instanceSnapshot.data!.data();

            if (instanceData == null) {
              return _buildErrorCard();
            }

            final status = instanceData['status']?.toString() ?? 'unknown';

            return _buildCard(context, app, status);
          },
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, MiniAppsModel app, String status) {
    final messageColor = widget.isSender
      ? context.isDarkMode ? ChatifyColors.popupColorDark : ChatifyColors.lightGrey
      : context.isDarkMode ? ChatifyColors.greenMessageBorderDark : ChatifyColors.greenMessageBubbleRecipient;
    final messageBorderColor = widget.isSender
      ? context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey
      : context.isDarkMode ? ChatifyColors.greenMessageDivider: ChatifyColors.messageBubbleRecipientBorder;

    return Container(
      width: 320,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: messageColor,
        border: Border.all(color: messageBorderColor, width: 1),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha(25), spreadRadius: 1, blurRadius: 2, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 3),
                Text(
                  app.developerName ?? 'Неизвестный разработчик',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400, color: ChatifyColors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildAppBanner(app),
          if (app.shortDescription?.isNotEmpty ?? false) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                app.shortDescription!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: ChatifyColors.darkGrey.withAlpha(20), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Icon(_getStatusIcon(status), size: 18, color: ChatifyColors.iconGrey),
                const SizedBox(width: 8),
                Expanded(child: Text(_getStatusText(status), style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
              ],
            ),
          ),

          if (!widget.isSender && status == 'pending') ...[
            const SizedBox(height: 12),
            CustomDivider(),
            GestureDetector(
              onTap: widget.onAccept,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    'Принять приглашение',
                    style: TextStyle(color: ChatifyColors.greenMessageButton, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppBanner(MiniAppsModel app) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: double.infinity,
        height: 170,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (app.coverUrl?.isNotEmpty ?? false)
              Image.network(app.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _buildBannerFallback())
            else
              _buildBannerFallback(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ChatifyColors.black.withAlpha(35), ChatifyColors.black.withAlpha(170)],
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAppIcon(app, size: 64),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      app.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ChatifyColors.white,
                        fontSize: ChatifySizes.fontSizeLg,
                        fontWeight: FontWeight.w500,
                        shadows: [Shadow(color: ChatifyColors.black.withAlpha(100), blurRadius: 5)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerFallback() {
    return Container(color: ChatifyColors.darkGrey, alignment: Alignment.center, child: Icon(Icons.apps_rounded, size: 50, color: ChatifyColors.iconGrey));
  }

  Widget _buildAppIcon(MiniAppsModel app, {double size = 52}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ChatifyColors.darkGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ChatifyColors.white.withAlpha(100), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: app.iconUrl?.isNotEmpty ?? false
          ? Image.network(app.iconUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _buildIconFallback(size))
          : _buildIconFallback(size),
      ),
    );
  }

  Widget _buildIconFallback(double size) {
    return Icon(Icons.apps_rounded, size: size * 0.55, color: ChatifyColors.white);
  }

  Widget _buildLoadingCard() {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(18)),
      child: const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded),
          SizedBox(width: 10),
          Expanded(child: Text('Не удалось загрузить мини-приложение', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400))),
        ],
      ),
    );
  }
}
