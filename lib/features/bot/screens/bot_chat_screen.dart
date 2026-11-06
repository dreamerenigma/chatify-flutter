import 'dart:developer';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:provider/provider.dart';
import '../../../api/apis.dart';
import '../../../api/bot_api.dart';
import '../../../core/enums/custom_scale_button_type.dart';
import '../../../core/enums/message_bubble_type.dart';
import '../../../domain/targets/bot_chat_target.dart';
import '../../../provider/wallpaper_provider.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/platforms/platform_utils.dart';
import '../../chat/models/user_model.dart';
import '../../chat/widgets/input/chat_input.dart';
import '../../chat/widgets/painters/triangle_painter.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/buttons/custom_scale_button.dart';
import '../models/bot_message_model.dart';
import '../models/bot_model.dart';
import '../widgets/bars/bot_app_bar.dart';
import '../widgets/messages/bot_message_meta.dart';
import '../widgets/messages/markdown_message.dart';

class BotChatScreen extends StatefulWidget {
  final BotModel bot;
  final UserModel user;

  const BotChatScreen({
    super.key,
    required this.bot,
    required this.user,
  });

  @override
  State<BotChatScreen> createState() => _BotChatScreenState();
}

class _BotChatScreenState extends State<BotChatScreen> {
  final FocusNode inputFocusNode = FocusNode();
  final Map<String, String> _botUsernameCache = {};
  late Stream<List<BotMessageModel>> messagesStream;
  bool showEmoji = false;
  bool isChatStarted = false;
  bool isStartingChat = false;
  bool isCheckingChat = true;
  String? startError;

  String? getBotIdFromCallbackData(String callbackData) {
    final parts = callbackData.split(':');

    if (parts.length != 2 || parts[0] != 'mybot') {
      return null;
    }

    return parts[1].isEmpty ? null : parts[1];
  }

  Stream<List<BotMessageModel>> watchBotMessages(String botId, String userId) {
    return BotApi.watchBotMessages(botId, userId);
  }

  Map<String, dynamic>? _getInlineKeyboard(BotMessageModel message) {
    final metadata = message.metadata;

    if (metadata == null) return null;

    final keyboard = metadata['keyboard'];

    if (keyboard is! Map) return null;

    if (keyboard['type'] != 'inline') return null;

    final buttons = keyboard['buttons'];

    if (buttons is! List || buttons.isEmpty) return null;

    return Map<String, dynamic>.from(keyboard);
  }

  @override
  void initState() {
    super.initState();
    messagesStream = watchBotMessages(widget.bot.id, APIs.me.id);
    _checkExistingChat();
  }

  @override
  void dispose() {
    inputFocusNode.dispose();
    super.dispose();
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

  Future<void> _checkExistingChat() async {
    try {
      final exists = await BotApi.hasBotChat(widget.bot.id, APIs.me.id);

      if (!mounted) return;

      setState(() {
        isChatStarted = exists;
        isCheckingChat = false;
      });
    } catch (e, stackTrace) {
      log('Ошибка проверки чата с ботом: $e\n$stackTrace');

      if (!mounted) return;

      setState(() {
        isCheckingChat = false;
      });
    }
  }

  Future<void> _startChat() async {
    if (isStartingChat || isChatStarted) return;

    setState(() {
      isStartingChat = true;
      startError = null;
    });

    try {
      await BotApi.addBotUser(widget.bot.id);
      await BotApi.sendBotMessage(widget.bot.id, '/start');

      if (!mounted) return;

      setState(() {
        isChatStarted = true;
      });
    } catch (e, stackTrace) {
      log('Ошибка запуска бота: $e\n$stackTrace');

      if (!mounted) return;

      setState(() {
        startError = 'Не удалось запустить бота. Попробуйте ещё раз.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isStartingChat = false;
        });
      }
    }
  }

  Future<void> _onInlineButtonPressed(String callbackData, String messageId) async {
    if (isStartingChat) return;

    setState(() {
      isStartingChat = true;
    });

    try {
      log('Нажата inline-кнопка: $callbackData');

      final updatedMessage = await BotApi.handleMyBotsCallback(
        botId: widget.bot.id,
        conversationId: APIs.me.id,
        messageId: messageId,
        callbackData: callbackData,
      );

      log('Сообщение успешно обновлено: ${updatedMessage.id}');
    } catch (e, stackTrace) {
      log('Ошибка обработки inline-кнопки: $e\n$stackTrace');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Не удалось выполнить действие: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isStartingChat = false;
        });
      }
    }
  }

  Future<String?> _getBotUsername(String botId) async {
    if (_botUsernameCache.containsKey(botId)) {
      return _botUsernameCache[botId];
    }

    try {
      final doc = await FirebaseFirestore.instance.collection('Bots').doc(botId).get();

      if (!doc.exists) return null;

      final username = doc.data()?['username']?.toString();

      if (username == null || username.isEmpty) return null;

      _botUsernameCache[botId] = username;

      return username;
    } catch (e) {
      log('Ошибка получения username бота: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BotAppBar(bot: widget.bot, user: widget.user),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: Stack(
          children: [
            Consumer<WallpaperProvider>(
              builder: (context, wallpaperProvider, child) {
                final backgroundImage = wallpaperProvider.getBackgroundImage(widget.bot.id, defaultImage: context.isDarkMode ? ChatifyImages.chatBackgroundDark : ChatifyImages.chatBackgroundLight);

                return Positioned.fill(child: Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage(backgroundImage), fit: BoxFit.cover))));
              },
            ),
            if (isCheckingChat)
              Positioned.fill(child: Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3))),
            if (!isCheckingChat && !isChatStarted)
              Positioned.fill(
                child: Center(
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.85,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    decoration: BoxDecoration(
                      color: context.isDarkMode ? ChatifyColors.black.withValues(alpha: 0.55) : ChatifyColors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.black, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(ChatifyVectors.masterBot, width: 60, height: 60, colorFilter: ColorFilter.mode(ChatifyColors.white, BlendMode.srcIn)),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Хотите узнать, что умеет бот?',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: ChatifySizes.fontSizeLg, fontWeight: FontWeight.w400),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(color: context.isDarkMode ? Colors.white70 : Colors.black54, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                              children: [
                                TextSpan(text: 'Нажмите «', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                                TextSpan(text: 'Начать', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                TextSpan(text: '», чтобы запустить чат с ботом и оценить его в деле', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (isChatStarted)
              Positioned.fill(
                bottom: 62,
                child: StreamBuilder<List<BotMessageModel>>(
                  stream: messagesStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3));
                    }

                    if (snapshot.hasError) {
                      log('Ошибка загрузки сообщений: ${snapshot.error}', stackTrace: snapshot.stackTrace);

                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text('Не удалось загрузить сообщения:\n${snapshot.error}', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400), textAlign: TextAlign.center),
                        ),
                      );
                    }

                    final messages = snapshot.data ?? [];

                    final startMessageIndex = messages.indexWhere((message) => message.senderType == 'user' && message.text == '/start');

                    if (messages.isEmpty) {
                      return Center(child: Text('Пока нет сообщений.', style: TextStyle(fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length + (isStartingChat ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= messages.length) {
                          return Padding(
                            padding: const EdgeInsets.all(12),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)),
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }

                        final message = messages[index];
                        final isCommandMessage = message.senderType == 'user' && message.text.startsWith('/');

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildBotMessageBubble(message, isStartCommand: isCommandMessage),
                            if (index == startMessageIndex)
                              _buildBotCommands(isBotMessage: true),
                          ],
                        );
                      },
                    );
                  }
                ),
              ),
            if (!isCheckingChat)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isChatStarted
                    ? _buildChatInput()
                    : Padding(
                        key: const ValueKey('start_chat'),
                        padding: const EdgeInsets.all(16),
                        child: SafeArea(
                          top: false,
                          child: CustomScaleButton(
                            onPressed: _startChat,
                            type: CustomScaleButtonType.filled,
                            label: Text('Начать чат', style: TextStyle(color: ChatifyColors.black, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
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

  Widget _buildChatInput() {
    return Padding(
      key: const ValueKey('chat_input'),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : MediaQuery.of(context).viewPadding.bottom),
      child: ChatInput(
        focusNode: inputFocusNode,
        onToggleEmojiKeyboard: toggleEmojiKeyboard,
        isReplyVisible: false,
        type: MessageBubbleType.recipient,
        isPressed: false,
        showAppsButton: false,
        user: APIs.me,
        chatTarget: BotChatTarget(widget.bot),
        replyMessage: null,
        replyUser: null,
        onClearReply: () {},
        showBotMenu: true,
        onBotMenuPressed: () {},
        onSendMessage: (text, mentions) async {
          await BotApi.sendBotMessage(widget.bot.id, text);
        },
      ),
    );
  }


  Widget _buildBotMessageBubble(BotMessageModel message, {bool isStartCommand = false}) {
    final isBotMessage = message.senderType == 'bot';
    final bubbleColor = isBotMessage
      ? (context.isDarkMode ? ChatifyColors.botMessageBubble : ChatifyColors.blueMessageLight)
      : (context.isDarkMode ? ChatifyColors.greenMessageBorderDark : ChatifyColors.greenMessageBubbleRecipient);
    final keyboard = _getInlineKeyboard(message);
    final hasReply = message.replyToMessageId != null;
    final hasActions = _getInlineKeyboard(message) != null;
    final hasInlineKeyboard = isBotMessage && keyboard != null;
    final maxWidth = MediaQuery.of(context).size.width * 0.8;

    return Align(
      alignment: isBotMessage ? Alignment.centerLeft : Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: isBotMessage ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasInlineKeyboard)
              SizedBox(
                width: maxWidth,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(left: 10, right: 10, top: 6, bottom: 4),
                      decoration: BoxDecoration(
                        color: bubbleColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(isBotMessage ? 0 : 14),
                          topRight: Radius.circular(isBotMessage ? 14 : 0),
                          bottomLeft: const Radius.circular(14),
                          bottomRight: const Radius.circular(14),
                        ),
                        border: Border(
                          top: hasReply
                            ? BorderSide.none
                            : BorderSide(
                            color: isBotMessage
                              ? (context.isDarkMode ? ChatifyColors.botMessageBubbleBorder.withValues(alpha: 0.5) : ChatifyColors.grey)
                              : (context.isDarkMode ? ChatifyColors.greenMessageDivider : ChatifyColors.messageBubbleRecipientBorder),
                            width: 1,
                          ),
                          left: BorderSide(
                            color: isBotMessage
                              ? (context.isDarkMode ? ChatifyColors.botMessageBubbleBorder.withValues(alpha: 0.5) : ChatifyColors.grey)
                              : (context.isDarkMode ? ChatifyColors.greenMessageDivider : ChatifyColors.messageBubbleRecipientBorder),
                            width: 1,
                          ),
                          right: BorderSide(
                            color: isBotMessage
                              ? (context.isDarkMode ? ChatifyColors.botMessageBubbleBorder.withValues(alpha: 0.5) : ChatifyColors.grey)
                              : (context.isDarkMode ? ChatifyColors.greenMessageDivider : ChatifyColors.messageBubbleRecipientBorder),
                            width: 1,
                          ),
                          bottom: hasActions
                              ? BorderSide.none
                              : BorderSide(
                            color: isBotMessage
                              ? (context.isDarkMode ? ChatifyColors.botMessageBubbleBorder.withValues(alpha: 0.5) : ChatifyColors.grey)
                              : (context.isDarkMode ? ChatifyColors.greenMessageDivider : ChatifyColors.messageBubbleRecipientBorder),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          MarkdownMessage(text: message.text),
                          const SizedBox(height: 5),
                          Align(alignment: Alignment.centerRight, child: BotMessageMeta(message: message, isWebOrWindows: isWebOrWindows)),
                        ],
                      ),
                    ),
                    _buildBotMessageTail(isBotMessage: isBotMessage),
                  ],
                ),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          padding: const EdgeInsets.only(left: 10, right: 10, top: 6, bottom: 4),
                          decoration: BoxDecoration(
                            color: bubbleColor,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(isBotMessage ? 0 : 14),
                              topRight: Radius.circular(isBotMessage ? 14 : 0),
                              bottomLeft: const Radius.circular(14),
                              bottomRight: const Radius.circular(14),
                            ),
                          ),
                          child: IntrinsicWidth(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                MarkdownMessage(text: message.text),
                                const SizedBox(height: 5),
                                Align(alignment: Alignment.centerRight, child: BotMessageMeta(message: message, isWebOrWindows: isWebOrWindows)),
                              ],
                            ),
                          ),
                        ),
                        _buildBotMessageTail(isBotMessage: isBotMessage),
                      ],
                    ),
                  ),
                ],
              ),
            if (hasInlineKeyboard)
              _buildInlineKeyboard(keyboard, message.id, isBotMessage: isBotMessage),
          ],
        ),
      ),
    );
  }

  Widget _buildBotMessageTail({required bool isBotMessage}) {
    final fillColor = isBotMessage
      ? (context.isDarkMode ? ChatifyColors.botMessageBubble : ChatifyColors.blueMessageLight)
      : (context.isDarkMode ? ChatifyColors.greenMessageBorderDark : ChatifyColors.greenMessageBubbleRecipient);

    return Positioned(
      top: 0.5,
      left: isBotMessage ? -9 : null,
      right: isBotMessage ? null : -9,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..scaleByDouble(isBotMessage ? -1.0 : 1.0, 1.0, 1.0, 1.0),
        child: CustomPaint(size: const Size(10, 10), painter: TrianglePainter(fillColor: fillColor, borderColor: fillColor),),
      ),
    );
  }

  Widget _buildBotCommands({required bool isBotMessage}) {
    final bubbleColor = isBotMessage
      ? (context.isDarkMode ? ChatifyColors.botMessageBubble : ChatifyColors.blueMessageLight)
      : (context.isDarkMode ? ChatifyColors.greenMessageBorderDark : ChatifyColors.greenMessageBubbleRecipient);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(right: 20, bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.botMessageBubble : ChatifyColors.grey,
            borderRadius: const BorderRadius.only(topLeft: Radius.zero, topRight: Radius.circular(16), bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                  children: [
                    TextSpan(
                      text: 'Я могу помочь вам в создании и управлении ботами Chatify. ''Если вы новичок в работе с Bot API, пожалуйста, ',
                      style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                    ),
                    TextSpan(
                      text: 'ознакомьтесь с руководством',
                      style: TextStyle(color: ChatifyColors.lightBlueLink, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                    TextSpan(text: '.', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Вы можете управлять мной, отправляя следующие команды:',
                style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 20),
              _buildCommandButton('/newbot', 'создать нового бота'),
              _buildCommandButton('/mybots', 'редактировать ваших ботов'),
              const SizedBox(height: 20),
              Text('Редактирование ботов', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
              _buildCommandButton('/setname', 'изменить имя бота'),
              _buildCommandButton('/setdescription', 'изменить описание бота'),
              _buildCommandButton('/setabouttext', 'изменить информацию «О боте»'),
              _buildCommandButton('/setuserpic', 'изменить фото профиля бота'),
              _buildCommandButton('/setcommands', 'изменить список команд'),
              _buildCommandButton('/deletebot', 'удалить бота'),
              const SizedBox(height: 20),
              Text('Настройки бота', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
              _buildCommandButton('/token', 'сгенерировать токен авторизации'),
              _buildCommandButton('/revoke', 'отозвать токен доступа к боту'),
              _buildCommandButton('/setinline', 'переключить инлайн-режим'),
              _buildCommandButton('/setinlinegeo', 'переключить запросы геолокации в инлайн-режиме'),
              _buildCommandButton('/setinlinefeedback', 'изменить настройки обратной связи в инлайн-режиме'),
              _buildCommandButton('/setjoingroups', 'разрешить добавление бота в группы?'),
              _buildCommandButton('/setprivacy', 'переключить режим конфиденциальности в группах'),
              const SizedBox(height: 20),
              Text('Веб-приложения', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
              _buildCommandButton('/myapps', 'редактировать ваши веб-приложения'),
              _buildCommandButton('/newapp', 'создать новое веб-приложение'),
              _buildCommandButton('/listapps', 'получить список ваших веб-приложений'),
              _buildCommandButton('/editapp', 'редактировать веб-приложение'),
              _buildCommandButton('/deleteapp', 'удалить существующее веб-приложение'),
              const SizedBox(height: 20),
              Text('Игры', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
              _buildCommandButton('/mygames', 'редактировать свои игры'),
              _buildCommandButton('/newgame', 'создать новую игру'),
              _buildCommandButton('/listgames', 'получить список ваших игр'),
              _buildCommandButton('/editgame', 'редактировать игру'),
              _buildCommandButton('/deletegame', 'удалить существующую игру'),
            ],
          ),
        ),
        Positioned(
          top: 1,
          left: -9,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scaleByDouble(-1.0, 1.0, 1.0, 1.0),
            child: CustomPaint(size: const Size(10, 10), painter: TrianglePainter(fillColor: bubbleColor, borderColor: bubbleColor)),
          ),
        ),
      ],
    );
  }

  Widget _buildCommandButton(String command, String description) {
    return Material(
      color: ChatifyColors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: ChatifyColors.transparent,
            borderRadius: BorderRadius.circular(4),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              highlightColor: context.isDarkMode ? ChatifyColors.lightBlueLink.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.5 * 255).toInt()),
              hoverColor: context.isDarkMode ? ChatifyColors.lightBlueLink.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey.withAlpha((0.4 * 255).toInt()),
              borderRadius: BorderRadius.circular(4),
              onTap: isStartingChat
                ? null
                : () async {
                    setState(() {
                      isStartingChat = true;
                    });

                    try {
                      await BotApi.sendBotMessage(widget.bot.id, command);
                    } catch (e, stackTrace) {
                      log('Ошибка выполнения команды $command: $e\n$stackTrace');
                    } finally {
                      if (mounted) {
                        setState(() {
                          isStartingChat = false;
                        });
                      }
                    }
                  },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(command, style: TextStyle(color: ChatifyColors.lightBlueLink, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
              ),
            ),
          ),
          const SizedBox(width: 3),
          Text('—', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          const SizedBox(width: 3),
          Expanded(
            child: Text(description, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, overflow: TextOverflow.ellipsis), maxLines: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineKeyboard(Map<String, dynamic> keyboard, String messageId, {required bool isBotMessage}) {
    final buttons = (keyboard['buttons'] as List).whereType<Map>().map((button) => Map<String, dynamic>.from(button)).toList();
    final columns = keyboard['columns'] is int ? (keyboard['columns'] as int).clamp(1, 4) : 2;

    const spacing = 4.0;

    final maxWidth = MediaQuery.of(context).size.width * 0.8;
    final buttonWidth = (maxWidth - spacing * (columns - 1)) / columns;

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: buttons.map((button) {
          final text = button['text']?.toString() ?? '';
          final callbackData = button['callbackData']?.toString() ?? '';
          final colSpan = button['colSpan'] is int ? (button['colSpan'] as int).clamp(1, columns) : 1;
          final isMyBotsButton = callbackData.startsWith('mybot:');
          final botId = isMyBotsButton ? callbackData.substring('mybot:'.length) : null;

          if (text.isEmpty || callbackData.isEmpty) {
            return const SizedBox.shrink();
          }

          return SizedBox(
            width: buttonWidth * colSpan + spacing * (colSpan - 1),
            child: Material(
              color: context.isDarkMode ? ChatifyColors.botMessageBubble : ChatifyColors.blueMessageLight,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                splashFactory: NoSplash.splashFactory,
                borderRadius: BorderRadius.circular(8),
                splashColor: context.isDarkMode ? ChatifyColors.darkGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                highlightColor: context.isDarkMode ? ChatifyColors.darkGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                hoverColor: context.isDarkMode ? ChatifyColors.darkGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
                onTap: isStartingChat
                  ? null
                  : () => _onInlineButtonPressed(callbackData, messageId),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        child: FutureBuilder<String?>(
                          future: botId != null ? _getBotUsername(botId) : null,
                          builder: (context, snapshot) {
                            final displayText = snapshot.data != null ? '@${snapshot.data}' : text;

                            return Text(
                              displayText,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: ChatifyColors.lightBlueLink, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                            );
                          },
                        )
                      ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
