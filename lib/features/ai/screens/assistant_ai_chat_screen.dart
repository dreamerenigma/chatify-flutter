import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:provider/provider.dart';
import '../../../api/ai_api.dart';
import '../../../provider/wallpaper_provider.dart';
import '../../../utils/constants/app_images.dart';
import '../../bot/widgets/inputs/bot_chat_input.dart';
import '../models/ai_conversation_model.dart';
import '../models/ai_message_model.dart';
import '../models/system_ai_model.dart';
import '../widgets/bars/system_ai_app_bar.dart';
import '../widgets/lists/assistant_ai_chat_message_list.dart';

class AssistantAIChatScreen extends StatefulWidget {
  final SystemAIModel assistant;

  const AssistantAIChatScreen({
    super.key,
    required this.assistant,
  });

  @override
  State<AssistantAIChatScreen> createState() => _AssistantAIChatScreenState();
}

class _AssistantAIChatScreenState extends State<AssistantAIChatScreen> {
  final FocusNode inputFocusNode = FocusNode();
  bool showEmoji = false;
  bool isLoading = true;
  bool isSending = false;
  String? error;
  AiConversationModel? conversation;
  List<AiMessageModel> messages = [];

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  @override
  void dispose() {
    inputFocusNode.dispose();
    super.dispose();
  }

  Future<void> _initializeChat() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      final conversations = await AIApi.getConversations();
      final assistantConversations = conversations.where((item) => item.assistantId == widget.assistant.id && !item.isArchived).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      if (assistantConversations.isNotEmpty) {
        conversation = assistantConversations.first;
      } else {
        conversation = await AIApi.createConversation(title: widget.assistant.name, assistantId: widget.assistant.id);
      }

      final loadedMessages = await AIApi.getMessages(conversation!.id);

      if (!mounted) return;

      setState(() {
        messages = loadedMessages;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _sendMessage(String text) async {
    final content = text.trim();

    if (content.isEmpty || isSending || conversation == null) {
      return;
    }

    setState(() {
      isSending = true;
    });

    try {
      final response = await AIApi.sendMessage(conversation!.id, content);

      if (!mounted) return;

      setState(() {
        messages.add(response.userMessage);
        messages.add(response.assistantMessage);
        isSending = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSending = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Не удалось отправить сообщение: $e')));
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

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      appBar: SystemAIAppBar(assistant: widget.assistant),
      body: Stack(
        children: [
          Consumer<WallpaperProvider>(
            builder: (context, wallpaperProvider, child) {
              final backgroundImage = wallpaperProvider.getBackgroundImage(widget.assistant.id, defaultImage: context.isDarkMode ? ChatifyImages.chatBackgroundDark : ChatifyImages.chatBackgroundLight);

              return Positioned.fill(child: Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage(backgroundImage), fit: BoxFit.cover))));
            },
          ),
          ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
            child: Column(
              children: [
                Expanded(child: AssistantAIChatMessageList(messages: messages, isLoading: isLoading, error: error, isSending: isSending)),
                Padding(
                  padding: EdgeInsets.only(bottom: isKeyboardVisible ? 0 : MediaQuery.of(context).viewPadding.bottom),
                  child: BotChatInput(focusNode: inputFocusNode, onToggleEmojiKeyboard: toggleEmojiKeyboard, onSendMessage: _sendMessage),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
