import 'dart:developer';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:chatify/features/chat/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getxify/getxify.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../api/apis.dart';
import '../../../api/chat_api.dart';
import '../../../config/config.dart';
import '../../../core/enums/call_type.dart';
import '../../../core/enums/message_bubble_type.dart';
import '../../../core/enums/message_type.dart';
import '../../../core/enums/selection_action_mode_type.dart';
import '../../../core/enums/snack_bar_position_type.dart';
import '../../../core/services/calls/agora_call_service.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../provider/wallpaper_provider.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/devices/device_utility.dart';
import '../../../utils/helper/date_util.dart';
import '../../../utils/popups/dialogs.dart';
import '../../calls/models/call_model.dart';
import '../../calls/models/call_result.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import '../controllers/chat_draft_controller.dart';
import '../models/message_model.dart';
import '../models/mini_call_data_model.dart';
import '../widgets/bars/chat_app_bar.dart';
import '../widgets/bars/selection_chat_app_bar.dart';
import '../widgets/cards/message_card.dart';
import '../widgets/dialogs/delete_recipient_message_dialog.dart';
import '../widgets/dialogs/delete_sender_message_dialog.dart';
import '../widgets/dialogs/message_update_dialog.dart';
import '../widgets/image/reply_image_preview_widget.dart';
import '../widgets/input/chat_input.dart';
import '../widgets/panels/blocked_chat_panel.dart';
import '../widgets/toolbar/emoji_toolbar.dart';
import '../widgets/widget/reply_location_review_widget.dart';
import '../widgets/widget/reply_sticker_preview_widget.dart';
import '../widgets/widget/reply_user_avatar_preview_widget.dart';
import '../widgets/widget/reply_video_message_preview_widget.dart';
import '../widgets/widget/reply_video_preview_widget.dart';

class ChatScreen extends StatefulWidget {
  final UserModel user;
  final File? fileToSend;

  const ChatScreen({
    super.key,
    required this.user,
    this.fileToSend,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with SingleTickerProviderStateMixin {
  final TextEditingController textController = TextEditingController();
  final FocusNode inputFocusNode = FocusNode();
  final ScrollController scrollController = ScrollController();
  final Map<String, String> _localImagePaths = {};
  final Set<String> _uploadingMessageIds = {};
  final Set<String> _failedMessageIds = {};
  final GlobalKey _messageViewportKey = GlobalKey();
  final Map<String, GlobalKey> _messageItemKeys = {};
  late final String draftKey;
  late final AnimationController animationController;
  late final Animation<double> opacityAnimation;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream;
  late AudioPlayer audioPlayer = AudioPlayer();
  bool isSelecting = false;
  bool isToolbarVisible = true;
  bool isIconVisible = false;
  bool showEmoji = false;
  bool isUploading = false;
  bool isEmojiToolbarVisible = true;
  bool isCallMinimized = false;
  bool isCallActive = false;
  bool isMuted = false;
  bool isUserBlocked = false;
  bool initialFileHandled = false;
  bool dateUpdateScheduled = false;
  bool _isAtChatTop = false;
  String? _floatingDate;
  CallType? activeCallType;
  CallModel? activeCall;
  List<MessageModel> list = [];
  List<MessageModel> messages = [];
  Set<int> selectedMessages = <int>{};
  MessageModel? replyMessage;
  UserModel? replyUser;

  bool _isDifferentDay(MessageModel current, MessageModel? previous) {
    if (previous == null) return true;

    final currentDate = current.sent.toDate();
    final previousDate = previous.sent.toDate();

    return currentDate.year != previousDate.year || currentDate.month != previousDate.month || currentDate.day != previousDate.day;
  }

  String _formatFloatingDate(MessageModel message) {
    final date = message.sent.toDate();
    final now = DateTime.now();
    final messageDate = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(messageDate).inDays;
    final locale = Localizations.localeOf(context).toString();

    if (difference == 0) {
      return 'Сегодня';
    }

    if (difference == 1) {
      return 'Вчера';
    }

    if (difference < 7) {
      return capitalize(DateFormat('EEEE', locale).format(date));
    }

    return DateFormat('d MMMM yyyy \'г.\'', locale).format(date);
  }

  String capitalize(String value) {
    if (value.isEmpty) return value;

    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  String _formatAudioDuration(int? seconds) {
    if (seconds == null || seconds <= 0) {
      return '0:00';
    }

    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatVoiceDuration(int? milliseconds) {
    if (milliseconds == null || milliseconds <= 0) {
      return '0:00';
    }

    final totalSeconds = milliseconds ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final remainingSeconds = totalSeconds % 60;

    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatVideoDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds % 60;

    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _getShortAddress(String address) {
    final parts = address.split(',').map((part) => part.trim()).toList();

    final streetIndex = parts.indexWhere((part) => RegExp(r'^(ул\.?|улица|пр-т|проспект|пер\.?|переулок|пр-д|проезд)\s*', caseSensitive: false).hasMatch(part));

    if (streetIndex == -1) {
      return address.trim();
    }

    var result = parts[streetIndex];

    if (streetIndex + 1 < parts.length && RegExp(r'^\d').hasMatch(parts[streetIndex + 1])) {
      result += ', ${parts[streetIndex + 1]}';
    }

    return result;
  }

  SelectionActionModeType get selectionActionMode {
    if (selectedMessages.isEmpty) {
      return SelectionActionModeType.normal;
    }

    final hasDeleted = selectedMessages.any((index) => list[index].deletedBy.contains(APIs.user.uid));
    final hasNormal = selectedMessages.any((index) => !list[index].deletedBy.contains(APIs.user.uid));

    if (hasDeleted && hasNormal) {
      return SelectionActionModeType.mixed;
    }

    if (hasDeleted) {
      return SelectionActionModeType.deleted;
    }

    return SelectionActionModeType.normal;
  }

  double _getInputCardWidth(BuildContext context) {
    final screenWidth = DeviceUtils.getScreenWidth(context);
    const buttonRadius = 24.0;
    final buttonWidth = buttonRadius * 2;
    final horizontalPadding = screenWidth * .015;
    final spacing = screenWidth * .0085;

    return screenWidth - horizontalPadding * 3.5 - 4 * 2 - spacing - buttonWidth;
  }

  @override
  void initState() {
    super.initState();
    audioPlayer = AudioPlayer();
    messagesStream = ChatApi.getAllMessages(widget.user);
    scrollController.addListener(onScroll);
    animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(animationController);
    _checkBlockedStatus();
    if (widget.fileToSend != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendInitialFile();
      });
    }
  }

  @override
  void dispose() {
    APIs.updateTypingStatus(false);
    scrollController.removeListener(onScroll);
    audioPlayer.dispose();
    textController.dispose();
    inputFocusNode.dispose();
    scrollController.dispose();
    animationController.dispose();
    super.dispose();
  }

  Future<void> _handleDeleteSelectedDeletedMessages() async {
    if (selectedMessages.isEmpty) return;

    final selected = selectedMessages.map((index) => list[index]).where((message) => message.deletedBy.contains(APIs.user.uid)).toList();

    if (selected.isEmpty) {
      _clearSelection();
      return;
    }

    try {
      for (final message in selected) {
        final deleted = await ChatApi.deleteMessageDocument(message);

        if (!deleted) {
          log('❌ Не удалось удалить документ: ${message.sent}');
        }
      }

      if (mounted) {
        _clearSelection();
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Ошибка полного удаления сообщений: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _handleReaction(MessageModel message, String reaction) async {
    await ChatApi.updateMessageReaction(message, reaction);
  }

  Future<void> _handleReactionForSelectedMessages(String reaction) async {
    final selected = selectedMessages.toList();

    setState(() {
      isSelecting = false;
      isEmojiToolbarVisible = false;
      selectedMessages.clear();
    });

    for (final index in selected) {
      final message = list[index];

      await _handleReaction(message, reaction);
    }
  }

  Future<void> _onCallFinished(CallResult result) async {
    await ChatApi.sendCallMessage(widget.user, result.type, result.status);
  }

  Future<void> _endActiveCall() async {
    try {
      final agoraCallService = Get.find<AgoraCallService>();
      await agoraCallService.leaveChannel();

      if (!mounted) return;

      setState(() {
        isCallActive = false;
        isCallMinimized = false;
        activeCallType = null;
      });
    } catch (e, stackTrace) {
      log('Error ending active call: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        isCallActive = false;
        isCallMinimized = false;
        activeCallType = null;
      });
    }
  }

  Future<void> _checkBlockedStatus() async {
    try {
      final blocked = await APIs.isUserBlocked(widget.user.id);

      if (!mounted) return;

      setState(() {
        isUserBlocked = blocked;
      });
    } on FirebaseException catch (e) {
      log('[Chat] Проверка блокировки не удалась: ${e.code}');
    }
  }

  Future<void> _unblockUser() async {
    try {
      Dialogs.showProgressBarDialog(context, title: 'Разблокировка', message: S.of(context).pleaseWait);

      await APIs.unBlockUser(widget.user);

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      setState(() {
        isUserBlocked = false;
      });

      CustomIconSnackBar.showAnimatedSnackBar(
        context,
        'Контакт разблокирован',
        icon: const Icon(BootstrapIcons.check_circle),
        iconColor: ChatifyColors.success,
        position: SnackBarPositionType.bottom,
        offset: 20,
      );
    } catch (e, st) {
      log('UNBLOCK USER: ERROR = $e');
      log('UNBLOCK USER: STACK = $st');

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      CustomIconSnackBar.showAnimatedSnackBar(
        context,
        'Не удалось разблокировать контакт',
        icon: const Icon(BootstrapIcons.exclamation_circle),
        iconColor: ChatifyColors.danger,
        position: SnackBarPositionType.bottom,
        offset: 20,
      );
    }
  }

  Future<void> _deleteChat() async {
    log('Тут будет удаление чата');
  }

  Future<void> _sendInitialFile() async {
    if (initialFileHandled || widget.fileToSend == null) return;

    initialFileHandled = true;

    try {
      await ChatApi.sendChatImage(widget.user, widget.fileToSend!);
    } catch (e, stackTrace) {
      log('INITIAL IMAGE SEND ERROR: $e', stackTrace: stackTrace);

      if (mounted) {
        CustomIconSnackBar.showAnimatedSnackBar(
          context,
          'Не удалось отправить изображение',
          icon: const Icon(BootstrapIcons.exclamation_circle),
          iconColor: ChatifyColors.danger,
          position: SnackBarPositionType.bottom,
          offset: 20,
        );
      }
    }
  }

  void _clearReply() {
    setState(() {
      replyMessage = null;
      replyUser = null;
    });
  }

  void scrollToBottom() {
    if (!scrollController.hasClients) return;
    scrollController.animateTo(scrollController.position.minScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void onScroll() {
    if (!mounted || !scrollController.hasClients) return;

    final shouldShowButton = scrollController.offset > 100;
    final position = scrollController.position;
    final isAtChatTop = position.pixels >= position.maxScrollExtent - 2;

    if (shouldShowButton == isIconVisible && isAtChatTop == _isAtChatTop) {
      return;
    }

    setState(() {
      isIconVisible = shouldShowButton;
      _isAtChatTop = isAtChatTop;
    });

    if (shouldShowButton) {
      animationController.forward();
    } else {
      animationController.reverse();
    }
  }

  void _toggleMessageSelection(int index) {
    setState(() {
      isEmojiToolbarVisible = true;

      if (isSelecting) {
        if (selectedMessages.contains(index)) {
          selectedMessages.remove(index);
        } else {
          selectedMessages.add(index);
        }

        if (selectedMessages.isEmpty) {
          _clearSelection();
        }
      }
    });
  }

  void _startSelection() {
    setState(() {
      isSelecting = true;
    });
  }

  void _clearSelection() {
    setState(() {
      selectedMessages.clear();
      isSelecting = false;
    });
  }

  void _handleUpdateMessage(MessageModel message) {
    ShowMessageUpdateDialog.showMessageUpdateDialog(context, message, () => setState(() => _clearSelection()));
  }

  void _handleDeleteSelectedMessages() {
    if (selectedMessages.isNotEmpty) {
      bool allFromCurrentUser = selectedMessages.every((index) => list[index].fromId == APIs.user.uid);

      if (allFromCurrentUser) {
        showDeleteSenderMessageDialog(context, selectedMessages.toList(), list, widget.user, onDeleted: _clearSelection);
      } else if (selectedMessages.every((index) => list[index].fromId != APIs.user.uid)) {
        showDeleteRecipientMessageDialog(context, selectedMessages.toList(), list, widget.user);
      } else {
        Get.snackbar(S.of(context).warning, S.of(context).pleaseSelectOnlyMessages);
      }
    }
  }

  void toggleEmojiKeyboard() {
    setState(() {
      showEmoji = !showEmoji;
      if (showEmoji) {
        inputFocusNode.unfocus();
      } else {
        inputFocusNode.requestFocus();
      }
    });
  }

  void _hideEmojiToolbarOnScroll() {
    if (!mounted || !isEmojiToolbarVisible) return;

    setState(() {
      isEmojiToolbarVisible = false;
    });
  }

  void _startReply() {
    if (selectedMessages.isEmpty) return;

    final index = selectedMessages.first;

    if (index < 0 || index >= list.length) return;

    final message = list[index];
    final UserModel user = message.fromId == APIs.user.uid ? APIs.me : widget.user;

    setState(() {
      replyMessage = message;
      replyUser = user;
      selectedMessages.clear();
      isSelecting = false;
    });
  }

  void _copySelectedMessage() {
    if (selectedMessages.isEmpty) return;

    final index = selectedMessages.first;

    if (index < 0 || index >= list.length) return;

    final message = list[index];

    Clipboard.setData(ClipboardData(text: message.msg));

    setState(() {
      selectedMessages.clear();
      isSelecting = false;
    });

    CustomIconSnackBar.showAnimatedSnackBar(
      context,
      'Сообщение скопировано!',
      icon: const Icon(BootstrapIcons.check_circle),
      iconColor: ChatifyColors.success,
      position: SnackBarPositionType.bottom,
      offset: 20,
    );
  }

  void _returnToCall() {
    setState(() {
      isCallMinimized = false;
    });
  }

  void _minimizeCall() {
    if (!mounted) return;

    setState(() {
      isCallActive = true;
      isCallMinimized = true;
    });
  }

  void _toggleMicrophone() {
    setState(() {
      isMuted = !isMuted;
    });

    if (isMuted) {
      audioPlayer.setVolume(0);
    } else {
      audioPlayer.setVolume(1);
    }
  }

  void _scheduleFloatingDateUpdate() {
    if (dateUpdateScheduled) return;

    dateUpdateScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      dateUpdateScheduled = false;

      if (!mounted) return;

      _updateFloatingDate();
    });
  }

  void _updateFloatingDate() {
    final viewportContext = _messageViewportKey.currentContext;

    if (viewportContext == null) return;

    final viewportObject = viewportContext.findRenderObject();

    if (viewportObject is! RenderBox || !viewportObject.hasSize) {
      return;
    }

    final viewportTop = viewportObject.localToGlobal(Offset.zero).dy;
    final viewportBottom = viewportTop + viewportObject.size.height;

    MessageModel? topMessage;
    double? topPosition;

    for (final message in list) {
      final itemContext = _messageItemKeys[message.id]?.currentContext;

      if (itemContext == null) continue;

      final renderObject = itemContext.findRenderObject();

      if (renderObject is! RenderBox || !renderObject.attached || !renderObject.hasSize) {
        continue;
      }

      final itemTop = renderObject.localToGlobal(Offset.zero).dy;
      final itemBottom = itemTop + renderObject.size.height;

      if (itemBottom <= viewportTop || itemTop >= viewportBottom) {
        continue;
      }

      if (topPosition == null || itemTop < topPosition) {
        topPosition = itemTop;
        topMessage = message;
      }
    }

    if (topMessage == null) return;

    final newDate = _formatFloatingDate(topMessage);

    if (_floatingDate != newDate) {
      setState(() {
        _floatingDate = newDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showMiniCallBar = isCallActive && isCallMinimized;
    final double appBarHeight = (Platform.isWindows ? kToolbarHeight + 10 : kToolbarHeight) + (showMiniCallBar ? 56 : 0);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(appBarHeight),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))]),
              child: isSelecting
                ? const SizedBox.shrink()
                : ChatAppBar(
                    user: widget.user,
                    callData: MiniCallDataModel(isActive: isCallActive, isMinimized: isCallMinimized, callType: activeCallType ?? CallType.audio, isMuted: isMuted),
                    onReturnToCall: _returnToCall,
                    onEndCall: _endActiveCall,
                    onToggleMicrophone: _toggleMicrophone,
                    onCallFinished: _onCallFinished,
                    onMinimizeCall: _minimizeCall,
                  )
            ),
            if (isSelecting && selectedMessages.isNotEmpty)
              Container(
                color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
                child: SelectionChatAppBar(
                  selectedMessages: selectedMessages,
                  list: list,
                  clearSelection: _clearSelection,
                  handleDeleteSelectedMessages: _handleDeleteSelectedMessages,
                  handleUpdateMessage: _handleUpdateMessage,
                  selectionActionMode: selectionActionMode,
                  handleDeleteDeletedMessages: _handleDeleteSelectedDeletedMessages,
                  onReply: _startReply,
                  onCopyMessage: _copySelectedMessage,
                  user: widget.user,
                ),
              ),
          ],
        ),
      ),
      backgroundColor: context.isDarkMode  ? ChatifyColors.black : ChatifyColors.white,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final Set<String> selectedReactions = selectedMessages.map((index) => list[index].reactions).whereType<String>().where((reaction) => reaction.isNotEmpty).toSet();
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    final user = APIs.me;
    final isMe = widget.user.id == user.id;

    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: Stack(
        children: [
          Consumer<WallpaperProvider>(
            builder: (context, wallpaperProvider, child) {
              final wallpaperKey = ChatApi.getConversationId(widget.user.id);
              final defaultImage = context.isDarkMode ? ChatifyImages.wallpaperDarkV3 : ChatifyImages.chatBackgroundLight;
              final backgroundImage = wallpaperProvider.getBackgroundImage(wallpaperKey, defaultImage: defaultImage);

              return Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage(backgroundImage), fit: BoxFit.cover)));
            },
          ),
          Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    StreamBuilder(
                      stream: messagesStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting || snapshot.connectionState == ConnectionState.none) {
                          return const SizedBox();
                        }

                        final data = snapshot.data?.docs;
                        final newList = data?.map((e) => MessageModel.fromJson(e.data(), id: e.id)).toList() ?? [];

                        newList.sort((a, b) => b.sent.compareTo(a.sent));

                        list = newList;

                        _scheduleFloatingDateUpdate();

                        if (list.isNotEmpty) {
                          ChatApi.markMessagesAsRead(list);
                        }

                        if (list.isEmpty) {
                          return Center(child: Text(S.of(context).hello, style: TextStyle(fontSize: ChatifySizes.fontSizeBg, fontWeight: FontWeight.w400)));
                        }

                        return ScrollbarTheme(
                          data: ScrollbarThemeData(thumbColor: WidgetStateProperty.all(ChatifyColors.darkerGrey)),
                          child: Scrollbar(
                            controller: scrollController,
                            thickness: 5,
                            thumbVisibility: false,
                            notificationPredicate: (notification) {
                              return notification.depth == 0;
                            },
                            child: NotificationListener<ScrollNotification>(
                              onNotification: (notification) {
                                if (notification is ScrollStartNotification) {
                                  _hideEmojiToolbarOnScroll();
                                }

                                if (notification is ScrollUpdateNotification || notification is ScrollEndNotification) {
                                  _scheduleFloatingDateUpdate();
                                }

                                return false;
                              },
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Container(
                                      key: _messageViewportKey,
                                      child: ListView.builder(
                                        controller: scrollController,
                                        reverse: true,
                                        itemCount: list.length,
                                        padding: EdgeInsets.only(top: DeviceUtils.getScreenHeight(context) * .01),
                                        physics: const ClampingScrollPhysics(),
                                        itemBuilder: (context, index) {
                                          final message = list[index];
                                          final previousMessage = index + 1 < list.length ? list[index + 1] : null;
                                          final showDateSeparator = _isDifferentDay(message, previousMessage);
                                          final itemKey = _messageItemKeys.putIfAbsent(message.id, () => GlobalKey());
                                      
                                          return Column(
                                            key: itemKey,
                                            children: [
                                              if (showDateSeparator)
                                                _buildDateSeparator(context, message, isOldestDateSeparator: index == list.length - 1),
                                              MessageCard(
                                                key: ValueKey(message.id),
                                                message: message,
                                                user: widget.user,
                                                localImagePath: _localImagePaths[message.id],
                                                isUploading: _uploadingMessageIds.contains(message.id),
                                                isUploadFailed: _failedMessageIds.contains(message.id),
                                                isSelected: selectedMessages.contains(index),
                                                onLongPress: () {
                                                  _startSelection();
                                                  _toggleMessageSelection(index);
                                                },
                                                onTap: () => _toggleMessageSelection(index),
                                                messages: list,
                                                onReply: (message) {
                                                  setState(() {
                                                    replyMessage = message;
                                                    replyUser = message.fromId == APIs.user.uid ? APIs.me : widget.user;
                                                  });
                                                },
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (isSelecting && selectedMessages.isNotEmpty && isEmojiToolbarVisible)
                      Positioned(
                        bottom: 100,
                        left: -5,
                        right: -5,
                        child: Center(
                          child: EmojiToolbar(
                            emojis: const ['👍', '❤️', '😂', '😮', '😥', '🙏', '👏', '🥰', '😴', '😭', '🔥', '🤣'],
                            selectedReactions: selectedReactions,
                            onAddPressed: toggleEmojiKeyboard,
                            onToggleKeyboard: toggleEmojiKeyboard,
                            onReactionPressed: (emoji) {
                              _handleReactionForSelectedMessages(emoji);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isUploading)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
                  ),
                ),
              if (replyMessage != null && replyUser != null)
                _buildReplyPreview(replyMessage!, replyUser!),
              Padding(
                padding: EdgeInsets.only(bottom: isKeyboardVisible ? 0 : MediaQuery.of(context).viewPadding.bottom),
                child: isUserBlocked
                  ? BlockedChatPanel(onDeleteChat: _deleteChat, onUnblock: _unblockUser)
                  : ChatInput(
                      focusNode: inputFocusNode,
                      onToggleEmojiKeyboard: toggleEmojiKeyboard,
                      isReplyVisible: replyMessage != null,
                      type: isMe ? MessageBubbleType.sender : MessageBubbleType.recipient,
                      isPressed: false,
                      chatTarget: widget.user,
                      user: widget.user,
                      replyMessage: replyMessage,
                      replyUser: replyUser,
                      onClearReply: () {
                        setState(() {
                          replyMessage = null;
                          replyUser = null;
                        });
                      },
                      onSendMessage: (text, mentions) async {
                        final replyId = replyMessage?.id;

                        try {
                          if (list.isEmpty) {
                            await APIs.sendFirstMessage(widget.user, text, MessageType.text, replyToMessageId: replyId, mentions: mentions);
                          } else {
                            await ChatApi.sendMessage(widget.user, text, MessageType.text, replyToMessageId: replyId, mentions: mentions);
                          }

                          final draftKey = '${widget.user.type.name}_${widget.user.id}';

                          await Get.find<ChatDraftController>().clearDraft(draftKey);
                        } catch (e) {
                          log('SEND MESSAGE ERROR: $e');
                        } finally {
                          _clearReply();
                        }
                      },
                    ),
              ),
            ],
          ),
          Positioned(
            bottom: 75 + MediaQuery.of(context).viewPadding.bottom,
            right: 15,
            child: IgnorePointer(
              ignoring: !isIconVisible,
              child: FadeTransition(
                opacity: opacityAnimation,
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: Theme(
                    data: Theme.of(context).copyWith(splashFactory: NoSplash.splashFactory),
                    child: FloatingActionButton(
                      onPressed: scrollToBottom,
                      backgroundColor: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.borderPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      mini: true,
                      child: Icon(Icons.keyboard_double_arrow_down_rounded, size: 25, color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!isSelecting)
            Positioned(
              top: 3,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  offset: _isAtChatTop ? const Offset(0, -1.5) : Offset.zero,
                  child: AnimatedOpacity(duration: const Duration(milliseconds: 200), curve: Curves.easeInOut, opacity: _isAtChatTop ? 0 : 1, child: _buildBadge()),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReplyPreview(MessageModel message, UserModel user) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: _getInputCardWidth(context),
        margin: const EdgeInsets.only(left: 10, top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.white,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Material(
                color: ChatifyColors.transparent,
                child: Ink(
                  decoration: BoxDecoration(
                    color: context.isDarkMode ? ChatifyColors.deepNight.withValues(alpha: 0.6) : ChatifyColors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      bottomLeft: Radius.circular(6),
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    splashFactory: NoSplash.splashFactory,
                    splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                    onTap: () {},
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 4,
                            decoration: BoxDecoration(color: colorsController.getColor(colorsController.selectedColorScheme.value),
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 16, top: 4, bottom: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                user.id == APIs.user.uid ? S.of(context).you : '${user.name}${user.surname.isNotEmpty ? ' ${user.surname}' : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: colorsController.getColor(colorsController.selectedColorScheme.value), fontSize: 15, fontWeight: FontWeight.w400),
                              ),
                              const SizedBox(height: 2),
                              _buildReplyMessagePreview(message),
                            ],
                          ),
                        ),
                        if (message.type == MessageType.videoMessage)
                          Positioned(right: 8, top: 4, child: ReplyVideoMessagePreviewWidget(videoPath: message.msg)),
                        if (message.type == MessageType.video)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: ReplyVideoPreviewWidget(videoPath: message.msg),
                          ),
                        if ((message.type == MessageType.image && message.mediaPaths.length <= 1) || message.type == MessageType.gif)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: ReplyImagePreviewWidget(imagePath: message.msg, type: message.type),
                          ),
                        if (message.type == MessageType.sticker)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: ReplyStickerPreviewWidget(imageUrl: message.msg),
                          ),
                        if (message.type == MessageType.location && message.location != null)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: ReplyLocationPreviewWidget(latitude: message.location!.latitude, longitude: message.location!.longitude, apiKey: Config.yandexStaticApiKey),
                          ),
                        if (message.type == MessageType.contact)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: ReplyUserAvatarPreviewWidget(user: user),
                          ),
                        if (message.type == MessageType.image &&
                            message.mediaPaths.length > 1)
                          Positioned(
                            top: -2,
                            right: -2,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  replyMessage = null;
                                  replyUser = null;
                                });
                              },
                              child: const SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 17,
                                  color: ChatifyColors.darkGrey,
                                ),
                              ),
                            ),
                          )
                        else if (message.type == MessageType.videoMessage || message.type == MessageType.video || message.type == MessageType.image)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  replyMessage = null;
                                  replyUser = null;
                                });
                              },
                              child: Container(
                                width: 17,
                                height: 17,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: context.isDarkMode ? ChatifyColors.darkGrey.withValues(alpha: 0.8) : ChatifyColors.white),
                                child: Icon(Icons.close_rounded, size: 15, color: ChatifyColors.darkerGrey),
                              ),
                            ),
                          )
                        else
                          Positioned(
                            top: -2,
                            right: -2,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  replyMessage = null;
                                  replyUser = null;
                                });
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                child: Icon(Icons.close_rounded, size: 17, color: ChatifyColors.darkGrey),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyMessagePreview(MessageModel message) {
    final fileName = message.documentName ?? 'Неизвестный документ';
    final pageCount = message.documentPagesCount;

    switch (message.type) {
      case MessageType.text:
        return Text(message.msg, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, height: 1.3));
      case MessageType.document:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(ChatifyVectors.documentOutline, width: 16, height: 16, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, BlendMode.srcIn)),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                pageCount != null ? '$fileName ($pageCount страниц)' : fileName,
                style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, overflow: TextOverflow.ellipsis), maxLines: 2,
              ),
            ),
          ],
        );
      case MessageType.sticker:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(ChatifyVectors.stickerFilled, width: 16, height: 16, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, BlendMode.srcIn)),
            const SizedBox(width: 5),
            Text('Стикер', style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ],
        );
      case MessageType.voice:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mic_none_outlined, size: 16, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey),
            const SizedBox(width: 4),
            Text(
              'Голосовое сообщение (${message.audioDuration != null ? _formatVoiceDuration(message.audioDuration!) : '0:00'})',
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.call:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(ChatifyVectors.phoneOutgoing, width: 14, height: 14, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, BlendMode.srcIn)),
            const SizedBox(width: 4),
            Text(
              'Аудиозвонок',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.audio:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.headset_outlined, size: 16, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey),
            const SizedBox(width: 4),
            Text(
              'Аудио: ${_formatAudioDuration(message.audioDuration)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.videoMessage:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(ChatifyVectors.videoCameraOutline, width: 14, height: 14, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, BlendMode.srcIn)),
            const SizedBox(width: 5),
            Text(
              'Видеозаметка (${message.videoDuration != null ? _formatVideoDuration(message.videoDuration!) : '0:00'})',
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.video:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_outlined, size: 16, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey),
            const SizedBox(width: 5),
            Text(
              'Видео: (${message.videoDuration != null ? _formatVideoDuration(message.videoDuration!) : '0:00'})',
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.image:
        final imageCount = message.mediaPaths.length;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_outlined, size: 16, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey),
            const SizedBox(width: 5),
            if (imageCount > 1) ...[
              Text(
                '$imageCount ',
                style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
              ),
            ],
            Text(
              'фото',
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.gif:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.gif, size: 16, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey),
            const SizedBox(width: 5),
            Text('GIF', style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ],
        );
      case MessageType.survey:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(ChatifyVectors.surveyFilled, width: 16, height: 16, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, BlendMode.srcIn)),
            const SizedBox(width: 4),
            Text(
              '${message.survey?.question}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.event:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_month_outlined, size: 16, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey),
            const SizedBox(width: 4),
            Text(
              '${message.event?.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      case MessageType.location:
        final location = message.location;
        final address = location == null ? '' : _getShortAddress(location.address);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(ChatifyVectors.locationOutline, width: 16, height: 16, colorFilter: ColorFilter.mode(context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, BlendMode.srcIn)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                address.isNotEmpty ? address : 'Местоположение',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
              ),
            ),
          ],
        );
      case MessageType.contact:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_outline_rounded, size: 16, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey),
            const SizedBox(width: 4),
            Text(
              'Контакт: ${widget.user.name} ${widget.user.surname}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ],
        );
      default:
        return Text(
          message.msg,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: ChatifySizes.fontSizeSm, color: context.isDarkMode ? ChatifyColors.textSecondary : ChatifyColors.darkGrey, fontWeight: FontWeight.w400),
        );
    }
  }

  Widget _buildBadge() {
    if (_floatingDate == null || _floatingDate!.isEmpty || _isAtChatTop) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: Container(
            key: ValueKey(_floatingDate),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.softGrey,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
            ),
            child: Text(
              _floatingDate!,
              style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSeparator(BuildContext context, MessageModel message, {bool isOldestDateSeparator = false}) {
    final date = message.sent.toDate();

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        margin: EdgeInsets.only(top: isOldestDateSeparator && _isAtChatTop ? 3 : 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: context.isDarkMode ? ChatifyColors.darkBackground : ChatifyColors.softGrey,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [BoxShadow(color: ChatifyColors.black.withAlpha((0.1 * 255).toInt()), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1))],
        ),
        child: Text(
          DateUtil.getCallDateTime(context: context, time: date, showTime: false),
          style: TextStyle(color: context.isDarkMode ? ChatifyColors.darkGrey : ChatifyColors.darkerGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
        ),
      ),
    );
  }
}
