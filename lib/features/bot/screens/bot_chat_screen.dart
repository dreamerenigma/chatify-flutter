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
import '../../../core/enums/message_type.dart';
import '../../../domain/targets/bot_chat_target.dart';
import '../../../provider/wallpaper_provider.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../chat/models/message_model.dart';
import '../../chat/models/user_model.dart';
import '../../chat/widgets/input/chat_input.dart';
import '../../chat/widgets/painters/triangle_painter.dart';
import '../../personalization/widgets/dialogs/light_dialog.dart';
import '../../utils/widgets/buttons/custom_scale_button.dart';
import '../models/bot_model.dart';
import '../widgets/bars/bot_app_bar.dart';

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
  final List<MessageModel> messages = [];
  bool showEmoji = false;
  bool isChatStarted = false;
  bool isStartingChat = false;
  bool isCheckingChat = true;
  String? startError;

  MessageModel _createStartMessage() {
    return MessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      toId: widget.bot.id,
      msg: '/start',
      read: '',
      fromId: APIs.me.id,
      sent: Timestamp.now(),
      type: MessageType.text,
      deletedBy: [],
      mentions: [],
      reactions: {},
      deletedAt: null,
      mediaPaths: [],
    );
  }

  MessageModel _createUserMessage(String text) {
    return MessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      toId: widget.bot.id,
      msg: text,
      read: '',
      fromId: APIs.me.id,
      sent: Timestamp.now(),
      type: MessageType.text,
      deletedBy: [],
      mentions: [],
      reactions: {},
      deletedAt: null,
      mediaPaths: [],
    );
  }

  @override
  void initState() {
    super.initState();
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
      final exists = await BotApi.hasBotChat(
        widget.bot.id,
        APIs.me.id,
      );

      if (!mounted) return;

      setState(() {
        isChatStarted = exists;
        isCheckingChat = false;

        if (exists && messages.isEmpty) {
          messages.add(_createUserMessage('/start'));
        }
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
      isChatStarted = true;
    });

    try {
      await BotApi.addBotUser(widget.bot.id);

      if (!mounted) return;

      setState(() {
        messages.add(_createStartMessage());
      });

      final response = await BotApi.sendBotMessage(widget.bot.id, '/start');

      if (!mounted) return;

      setState(() {
        messages.add(
          MessageModel(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            toId: APIs.me.id,
            msg: response,
            read: '',
            fromId: widget.bot.id,
            sent: Timestamp.now(),
            type: MessageType.text,
            deletedBy: [],
            mentions: [],
            reactions: {},
            deletedAt: null,
            mediaPaths: [],
          ),
        );
      });
    } catch (e) {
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
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length + (isStartingChat ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= messages.length) {
                      return Padding(
                        padding: EdgeInsets.all(12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 2)),
                        ),
                      );
                    }

                    final message = messages[index];
                    final isBotMessage = message.fromId == widget.bot.id;
                    final isFirstBotReply = isBotMessage && messages.take(index).where((item) => item.fromId == widget.bot.id).isEmpty;
                    final isStartMessage = message.fromId == APIs.me.id && message.msg == '/start';
                    final isCommandMessage = message.fromId == APIs.me.id && message.msg.startsWith('/');

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildMessageBubble(message, isStartCommand: isCommandMessage),
                        if (isStartMessage || isFirstBotReply)
                          _buildBotCommands(),
                      ],
                    );
                  },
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
          await BotApi.sendBotMessage(widget.bot.id, text, mentions: mentions);
        },
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message, {bool isStartCommand = false}) {
    final isBotMessage = message.fromId == widget.bot.id;
    final bubbleColor = context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey;
    final textColor = isStartCommand ? ChatifyColors.lightBlueLink : (context.isDarkMode ? Colors.white : Colors.black);

    return Align(
      alignment:
      isBotMessage ? Alignment.centerLeft : Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment:
          isBotMessage ? MainAxisAlignment.start : MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bubbleColor,
                      borderRadius: BorderRadius.only(topLeft: const Radius.circular(14), topRight: Radius.zero, bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)),
                    ),
                    child: Text(message.msg, style: TextStyle(color: textColor, fontSize: ChatifySizes.fontSizeMd, fontWeight: FontWeight.w400)),
                  ),
                  _buildMessageTail(message: message, isPressed: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageTail({required MessageModel message, required bool isPressed}) {
    final isBotMessage = message.fromId == widget.bot.id;
    final fillColor = isPressed ? (context.isDarkMode ? ChatifyColors.darkerGrey : ChatifyColors.grey) : (context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey);

    return Positioned(
      top: 1,
      left: isBotMessage ? -5 : null,
      right: isBotMessage ? null : -9,
      child: CustomPaint(size: const Size(10, 10), painter: TrianglePainter(fillColor: fillColor, borderColor: fillColor)),
    );
  }

  Widget _buildBotCommands() {
    final bubbleColor = context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(right: 20, bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.isDarkMode ? ChatifyColors.youngNight : ChatifyColors.grey,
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
    return InkWell(
      onTap: isStartingChat ? null : () async {
        final userMessage = _createUserMessage(command);

        setState(() {
          isStartingChat = true;
          messages.add(userMessage);
        });

        try {
          final response = await BotApi.sendBotMessage(widget.bot.id, command);

          if (!mounted) return;

          setState(() {
            messages.add(
              MessageModel(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                toId: APIs.me.id,
                msg: response,
                read: '',
                fromId: widget.bot.id,
                sent: Timestamp.now(),
                type: MessageType.text,
                deletedBy: [],
                mentions: [],
                reactions: {},
                deletedAt: null,
                mediaPaths: [],
              ),
            );
          });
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
      borderRadius: BorderRadius.circular(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(command, style: TextStyle(color: ChatifyColors.lightBlueLink, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          SizedBox(width: 3),
          Text('—', style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400)),
          SizedBox(width: 3),
          Expanded(child: Text(description, style: TextStyle(fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400, overflow: TextOverflow.ellipsis), maxLines: 1)),
        ],
      ),
    );
  }
}
