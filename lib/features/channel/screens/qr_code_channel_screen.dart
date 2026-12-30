import 'dart:developer';
import 'dart:math' hide log;
import 'package:chatify/core/services/media/media_service.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:chatify/features/utils/widgets/widgets/qr_code.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:chatify/utils/constants/app_vectors.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/core/src/get_main.dart';
import 'package:getxify/instance/src/extension_instance.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class QrCodeChannelScreen extends StatefulWidget {
  final ChannelModel channel;

  const QrCodeChannelScreen({
    super.key,
    required this.channel,
  });

  @override
  State<QrCodeChannelScreen> createState() => _QrCodeChannelScreenState();
}

class _QrCodeChannelScreenState extends State<QrCodeChannelScreen> {
  late String shareId;
  late String shareLink;
  late Future<String?> _channelImageUrl;

  bool get _hasValidChannelImage {
    final uri = Uri.tryParse(widget.channel.image);

    return uri != null && uri.hasAuthority && uri.host.isNotEmpty && (uri.scheme == 'https' || uri.scheme == 'http');
  }

  @override
  void initState() {
    super.initState();
    _generateQrCode();
    _channelImageUrl = _loadChannelImageUrl();
  }

  String _generateUniqueId({int length = 16}) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random random = Random();

    return List.generate(length, (index) => chars[random.nextInt(chars.length)]).join();
  }

  void _generateQrCode() {
    shareId = _generateUniqueId();
    shareLink = 'Добавьте меня в список контактов Chatify. https://chat.chatify.ru/qr/$shareId';
  }

  Future<String?> _loadChannelImageUrl() async {
    final path = widget.channel.image.trim();

    if (path.isEmpty) return null;

    try {
      final url = await Get.find<MediaService>().getUrl(path);

      log('Channel image URL: $url');

      return url;
    } catch (e, st) {
      log('Failed to resolve channel image URL: $e', stackTrace: st);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    log('Channel ID: ${widget.channel.id}');
    log('Channel image: ${widget.channel.image}');
    log('Has valid image: $_hasValidChannelImage');

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
            boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: Column(
            children: [
              AppBar(
                title: Text('QR код', style: TextStyle(fontSize: ChatifySizes.fontSizeMg, fontWeight: FontWeight.w400)),
                titleSpacing: 0,
                backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 25),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                actions: [
                  IconButton(
                    style: IconButton.styleFrom(overlayColor: ChatifyColors.transparent, splashFactory: NoSplash.splashFactory),
                    icon: Icon(Icons.share_outlined, size: 25),
                    onPressed: () async {
                      final text = 'Подписывайтесь на ${widget.channel.name} канал в Chatify: ''https://chatify.ru/p.ru/channel/${widget.channel.id}';

                      await SharePlus.instance.share(ShareParams(text: text, title: widget.channel.name));
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                          padding: const EdgeInsets.only(top: 80, bottom: 30),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: ChatifyColors.white, borderRadius: BorderRadius.circular(12)),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: ChatifyQrCode(data: shareLink, size: 180, backgroundColor: ChatifyColors.white, foregroundColor: ChatifyColors.black),
                                ),
                              ),
                              SvgPicture.asset(ChatifyVectors.logo, width: 40, height: 40),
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
                                  backgroundColor: ChatifyColors.darkerGrey,
                                  child: FutureBuilder<String?>(
                                    future: _channelImageUrl,
                                    builder: (context, snapshot) {
                                      final imageUrl = snapshot.data;

                                      if (snapshot.connectionState != ConnectionState.done || imageUrl == null || imageUrl.isEmpty) {
                                        return SvgPicture.asset(ChatifyVectors.channel, height: 30, width: 30, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn));
                                      }

                                      return ClipOval(
                                        child: Image.network(
                                          imageUrl,
                                          width: 48,
                                          height: 48,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            log('Channel image rendering error: $error');

                                            return SvgPicture.asset(ChatifyVectors.channel, height: 30, width: 30, colorFilter: ColorFilter.mode(ChatifyColors.darkGrey, BlendMode.srcIn));
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(widget.channel.name, style: TextStyle(color: context.isDarkMode ? ChatifyColors.white : ChatifyColors.black, fontSize: 17, fontWeight: FontWeight.w400)),
                              Text('Chatify channel', style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.2)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Если поделиться этим QR-кодом канала с кем-либо, этот человек сможет отсканировать его своей камерой, чтобы посмотреть ваш канал и подписаться на него.',
                textAlign: TextAlign.center,
                style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
