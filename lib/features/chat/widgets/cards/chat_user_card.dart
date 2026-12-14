import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:chatify/routes/custom_page_route.dart';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:heroicons/heroicons.dart';
import '../../../../../api/apis.dart';
import '../../../../../generated/l10n/l10n.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/helper/date_util.dart';
import '../../../../api/chat_api.dart';
import '../../../../common/enums/date_format_type.dart';
import '../../../../core/enums/call_status_type.dart';
import '../../../../core/enums/call_type.dart';
import '../../../../core/enums/message_type.dart';
import '../../../../utils/constants/app_vectors.dart';
import '../../../../utils/devices/device_utility.dart';
import '../../../../utils/platforms/platform_utils.dart';
import '../../../community/widgets/shimmers/shimmer_effect.dart';
import '../../../home/widgets/dialogs/edit_settings_chat_dialog.dart';
import '../../../home/widgets/dialogs/profile_dialog.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../controllers/chat_draft_controller.dart';
import '../../models/message_model.dart';
import '../../screens/chat_screen.dart';

class ChatUserCard extends StatefulWidget {
  final UserModel user;
  final ValueChanged<UserModel> onUserSelected;
  final bool isSelected;
  final bool isPinned;
  final bool isMuted;

  const ChatUserCard({
    super.key,
    required this.user,
    required this.onUserSelected,
    required this.isSelected,
    this.isPinned = false,
    this.isMuted = false,
  });

  @override
  State<ChatUserCard> createState() => ChatUserCardState();
}

class ChatUserCardState extends State<ChatUserCard> {
  bool isLoadingProfileImage = false;
  bool isLongPressed = false;
  int _profileImageRequestId = 0;
  String? profileImageUrl;

  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final minutes = duration.inMinutes;
    final remindSeconds = duration.inSeconds % 60;

    return '$minutes:${remindSeconds.toString().padLeft(2, '0')}';
  }

  String _formatAudioDuration(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  @override
  void didUpdateWidget(covariant ChatUserCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.image != widget.user.image) {
      profileImageUrl = null;
      _loadProfileImage();
    }
  }

  Future<void> _loadProfileImage() async {
    final requestId = ++_profileImageRequestId;
    final imagePath = widget.user.image.trim();

    if (imagePath.isEmpty) {
      if (!mounted) return;

      setState(() {
        profileImageUrl = null;
        isLoadingProfileImage = false;
      });
      return;
    }

    setState(() {
      isLoadingProfileImage = true;
    });

    try {
      final url = await APIs.getMediaUrl(imagePath);

      if (!mounted || requestId != _profileImageRequestId) return;

      setState(() {
        profileImageUrl = url;
        isLoadingProfileImage = false;
      });
    } catch (e, stackTrace) {
      log('PROFILE IMAGE URL ERROR: $e', stackTrace: stackTrace);

      if (!mounted || requestId != _profileImageRequestId) return;

      setState(() {
        profileImageUrl = null;
        isLoadingProfileImage = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(left: isWindows ? 16 : 8, right: isWindows ? 15 : 8, bottom: 6),
      elevation: isWindows ? widget.isSelected ? 2 : 0.5 : widget.isSelected ? 2 : 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: widget.isSelected ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()) : null,
      child: GestureDetector(
        onSecondaryTapDown: (details) {
          if (isWindows) {
            Future.delayed(Duration(milliseconds: 100), () {
              showEditSettingsChatDialog(context, details.globalPosition);
            });
          }
        },
        onLongPress: () {
          if (isWindows) {
            setState(() {
              isLongPressed = true;
            });
          } else {
            widget.onUserSelected(widget.user);
          }
        },
        onLongPressUp: () {
          if (isWindows) {
            setState(() {
              isLongPressed = false;
            });
          }
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: isWindows
              ? isLongPressed || widget.isSelected
                ? context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.5 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.5 * 255).toInt())
                : context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightBackground
              : widget.isSelected
                ? colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt())
                : context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightBackground,
          ),
          child: InkWell(
            mouseCursor: SystemMouseCursors.basic,
            borderRadius: BorderRadius.circular(15),
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {
              if (isWindows) {
                widget.onUserSelected(widget.user);
              } else {
                Navigator.push(context, createPageRoute(ChatScreen(user: widget.user)));
              }
            },
            child: StreamBuilder(
              stream: ChatApi.getLastMessage(widget.user),
              builder: (context, snapshot) {
                final data = snapshot.data?.docs;
                final list = data?.map((e) => MessageModel.fromJson(e.data(), id: e.id)).toList() ?? [];
                final message = list.isNotEmpty ? list.first : null;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Stack(
                        alignment: Alignment.centerRight,
                        clipBehavior: Clip.none,
                        children: [
                          Material(
                            color: ChatifyColors.transparent,
                            child: InkWell(
                              mouseCursor: SystemMouseCursors.basic,
                              borderRadius: BorderRadius.circular(30),
                              onTap: () {
                                if (!isWindows) {
                                  showDialog(context: context, builder: (_) => ProfileDialog(user: widget.user));
                                }
                              },
                              child: Builder(
                                builder: (context) {
                                  final size = isWindows ? 46.0 : DeviceUtils.getScreenHeight(context) * .055;

                                  if (isLoadingProfileImage) {
                                    return ClipOval(child: ShimmerEffect(width: size, height: size, borderRadius: size, angle: -0.16));
                                  }

                                  if (profileImageUrl == null || profileImageUrl!.isEmpty) {
                                    return ClipOval(child: _profileImageError(context, size));
                                  }

                                  return ClipOval(
                                    child: CachedNetworkImage(
                                      key: ValueKey(profileImageUrl),
                                      width: size,
                                      height: size,
                                      imageUrl: profileImageUrl!,
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) {
                                        return _profileImageError(context, size);
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          if (!isWindows && !isLoadingProfileImage && widget.user.isOnline)
                            Positioned(
                              right: 2,
                              bottom: 0,
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ChatifyColors.check,
                                  border: Border.all(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, width: 1.5),
                                ),
                              ),
                            ),
                          if (!isWindows && widget.isSelected)
                            Positioned(
                              bottom: -3,
                              right: -2,
                              child: Container(
                                width: 23,
                                height: 23,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colorsController.getColor(colorsController.selectedColorScheme.value),
                                  border: Border.all(color: context.isDarkMode ? ChatifyColors.black : ChatifyColors.white, width: 1.5),
                                ),
                                child: const Icon(Icons.check_rounded, size: 16, color: ChatifyColors.black),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StreamBuilder<int>(
                          stream: ChatApi.getUnreadMessagesCount(widget.user),
                          builder: (context, snapshot) {
                            final unreadCount = snapshot.data ?? 0;
                            final hasUnread = unreadCount > 0;
                            final accentColor = colorsController.getColor(colorsController.selectedColorScheme.value);
                            final bool isSelf = APIs.user.uid == widget.user.id;
                            final bool showUnread = hasUnread && !isSelf;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        widget.user.id == FirebaseAuth.instance.currentUser?.uid ? '${widget.user.phoneNumber} (Вы)' : '${widget.user.name}''${widget.user.surname.isNotEmpty ? ' ${widget.user.surname}' : ''}',
                                        style: TextStyle(
                                          fontSize: isWindows ? ChatifySizes.fontSizeSm : ChatifySizes.fontSizeMd,
                                          fontFamily: 'Helvetica',
                                          fontWeight: isWindows ? FontWeight.w400 : FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    if (message != null)
                                      Text(
                                        DateUtil.getLastMessageTime(context: context, time: message.sent.toDate(), formatType: DateFormatType.numeric),
                                        style: TextStyle(
                                          color: showUnread
                                            ? accentColor : isWindows ? context.isDarkMode ? ChatifyColors.grey : ChatifyColors.black
                                            : context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary,
                                          fontSize: ChatifySizes.fontSizeLm,
                                          fontWeight: hasUnread ? FontWeight.w500 : FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Obx(() {
                                        final draftKey = '${widget.user.type.name}_${widget.user.id}';
                                        final draft = Get.find<ChatDraftController>().drafts[draftKey];

                                        if (draft != null && draft.trim().isNotEmpty) {
                                          return RichText(
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            text: TextSpan(
                                              children: [
                                                TextSpan(text: 'Черновик: ', style: TextStyle(color: ChatifyColors.greenSlate, fontSize: 15, fontWeight: FontWeight.w400)),
                                                TextSpan(
                                                  text: draft,
                                                  style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                                                ),
                                              ],
                                            ),
                                          );
                                        }

                                        if (message != null) {
                                          if (message.type == MessageType.call) {
                                            return _buildCallPreview(context, message);
                                          }

                                          if (message.msg.isNotEmpty) {
                                            return _buildMessagePreview(context, message);
                                          }
                                        }

                                        return Text(
                                          widget.user.about,
                                          style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      }),
                                    ),
                                    const SizedBox(width: 8),
                                    if (showUnread)
                                      Container(
                                        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                        decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
                                        alignment: Alignment.center,
                                        child: Text(
                                          unreadCount > 99 ? '99+' : '$unreadCount',
                                          style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeXs, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileImageError(BuildContext context, double size) {
    return Container(
      width: size,
      height: size,
      color: context.isDarkMode ? ChatifyColors.softNight : ChatifyColors.grey,
      alignment: Alignment.center,
      child: SvgPicture.asset(ChatifyVectors.profile, width: size, height: size),
    );
  }

  Widget _buildCallPreview(BuildContext context, MessageModel call) {
    final isMyCall = call.fromId == APIs.user.uid;
    final isVideo = call.callType == CallType.video;
    final isMissed = !isMyCall && (call.callStatus == CallStatusType.missed || call.callStatus == CallStatusType.noAnswer);

    final title = isMissed
      ? (isVideo ? 'Пропущенный видеозвонок' : 'Пропущенный аудиозвонок')
      : (isVideo ? 'Видеозвонок' : 'Аудиозвонок');

    final icon = isMissed
      ? (isVideo ? ChatifyVectors.videoCameraIncoming : ChatifyVectors.phoneIncoming)
      : (isMyCall
        ? (isVideo ? ChatifyVectors.videoCameraOutgoing : ChatifyVectors.phoneOutgoing)
        : (isVideo ? ChatifyVectors.videoCameraIncoming : ChatifyVectors.phoneIncoming));

    final iconColor = isMissed ? ChatifyColors.danger : context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary;

    return Row(
      children: [
        SvgPicture.asset(icon, width: 13, height: 13, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn)),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
          ),
        ),
      ],
    );
  }

  Widget _buildMessagePreview(BuildContext context, MessageModel message) {
    final showDoubleCheck = !{MessageType.videoMessage, MessageType.voice, MessageType.call}.contains(message.type);

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              if (showDoubleCheck) ...[
                SvgPicture.asset(
                  ChatifyVectors.doubleCheck,
                  width: 18,
                  height: 18,
                  colorFilter: ColorFilter.mode(
                    message.read.isNotEmpty ? ChatifyColors.blue : context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              if (message.type == MessageType.gif) ...[
                HeroIcon(HeroIcons.gif, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, size: 20),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    S.of(context).gif,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.sticker) ...[
                SvgPicture.asset(ChatifyVectors.stickerFilled, width: 22, height: 22, colorFilter: ColorFilter.mode( context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, BlendMode.srcIn)),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Стикер',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.image) ...[
                Icon(Icons.image, size: 17, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    message.caption?.trim().isNotEmpty == true ? message.caption!.trim() : S.of(context).photo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.video) ...[
                Icon(Icons.videocam, size: 22, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    message.caption?.trim().isNotEmpty == true ? message.caption!.trim() : S.of(context).video,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.videoMessage) ...[
                Icon(Icons.video_camera_front_outlined, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, size: 20),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Видеозаметка (${message.videoDuration != null ? _formatDuration(message.videoDuration!) : '0:00'})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.audio) ...[
                Icon(Icons.audiotrack, size: 21, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    S.of(context).audio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.voice) ...[
                Icon(Icons.mic_rounded, size: 18, color: ChatifyColors.green),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Голосовое сообщение (${message.audioDuration != null ? _formatAudioDuration(message.audioDuration!) : '0:00'})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.document) ...[
                SvgPicture.asset(ChatifyVectors.documentFilled, width: 18, height: 18, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, BlendMode.srcIn)),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    message.documentName ?? S.of(context).unknownDocument,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.contact) ...[
                Icon(Icons.person_rounded, size: 17, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    widget.user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else if (message.type == MessageType.survey) ...[
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Проголосовал(-а):',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                        ),
                      ),
                      const SizedBox(width: 4),
                      SvgPicture.asset(ChatifyVectors.surveyFilled, width: 14, height: 14, colorFilter: ColorFilter.mode(context.isDarkMode? ChatifyColors.darkGrey: ChatifyColors.textSecondary,BlendMode.srcIn)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          message.survey?.question ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (message.type == MessageType.event) ...[
                Icon(Icons.calendar_month_outlined, size: 18, color:context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary),
                const SizedBox(width: 5),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: Text(
                      'создал(-а) мероприятие "${message.event?.name ?? ''}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                    ),
                  ),
                ),
              ] else if (message.type == MessageType.location) ...[
                Icon(Icons.location_on_rounded, size: 17, color:context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    S.of(context).location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ] else ...[
                Flexible(
                  child: Text(
                    message.msg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.isMuted || widget.isPinned) ...[
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isMuted) ...[
                SvgPicture.asset(
                  ChatifyVectors.notificationNoneFilled,
                  width: 16,
                  height: 16,
                  colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, BlendMode.srcIn),
                ),
              ],
              if (widget.isMuted && widget.isPinned)
                const SizedBox(width: 8),
              if (widget.isPinned) ...[
                SvgPicture.asset(
                  ChatifyVectors.pin,
                  width: 16,
                  height: 16,
                  colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.textSecondary, BlendMode.srcIn),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

