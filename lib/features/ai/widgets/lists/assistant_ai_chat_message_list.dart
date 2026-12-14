import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../../utils/widgets/cards/info_card.dart';
import '../../models/ai_message_model.dart';
import '../contents/assistant_ai_content.dart';

class AssistantAIChatMessageList extends StatefulWidget {
  final List<AiMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final String? error;
  final ValueChanged<String>? onCategorySelected;

  const AssistantAIChatMessageList({
    super.key,
    required this.messages,
    this.isLoading = false,
    this.isSending = false,
    this.error,
    this.onCategorySelected,
  });

  @override
  State<AssistantAIChatMessageList> createState() =>
      _AssistantAIChatMessageListState();
}

class _AssistantAIChatMessageListState
    extends State<AssistantAIChatMessageList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant AssistantAIChatMessageList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.messages.length != oldWidget.messages.length ||
        widget.isSending != oldWidget.isSending) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildMessage(AiMessageModel message) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? colorsController.getColor(colorsController.selectedColorScheme.value): ChatifyColors.blackGrey,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message.content, style: TextStyle(color: isUser ? Colors.white : Colors.white, fontSize: 15)),
            if (message.isFailed && message.error != null) ...[
              const SizedBox(height: 6),
              Text(message.error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty && !widget.isSending) {
      return Center(
        child: SingleChildScrollView(
          child: AssistantAIContent(
            onCategorySelected:
            widget.isLoading ? null : widget.onCategorySelected,
          ),
        ),
      );
    }

    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        itemCount: widget.messages.length + 1 + (widget.isSending ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == 0) {
            return InfoCard(
              text:
              'Сообщения могут быть сгенерированы ИИ и могут оказаться неточными или неуместными.',
              textColor: ChatifyColors.darkGrey,
              moreText: '',
              margin: const EdgeInsets.only(
                left: 35,
                right: 35,
                top: 14,
              ),
              onTap: () {},
            );
          }

          final messageIndex = index - 1;

          if (messageIndex < widget.messages.length) {
            return _buildMessage(widget.messages[messageIndex]);
          }

          return const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      ),
    );
  }
}