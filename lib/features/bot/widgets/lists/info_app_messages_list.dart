import 'package:chatify/core/enums/message_bubble_type.dart';
import 'package:chatify/features/chat/widgets/messages/message_bubble.dart';
import 'package:chatify/features/chat/widgets/painters/triangle_painter.dart';
import 'package:chatify/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:chatify/utils/constants/app_colors.dart';
import 'package:chatify/utils/constants/app_keys.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chatify/core/enums/message_type.dart';
import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/features/bot/widgets/messages/info_app_message_card.dart';
import 'package:chatify/features/bot/widgets/messages/info_survey_message.dart';
import 'package:getxify/utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class InfoAppMessagesList extends StatefulWidget {
  final String infoChatId;
  final String? initialMessageId;
  final ValueChanged<int>? onNavigateToTab;

  const InfoAppMessagesList({
    super.key,
    required this.infoChatId,
    this.initialMessageId,
    this.onNavigateToTab,
  });

  @override
  State<InfoAppMessagesList> createState() => _InfoAppMessagesListState();
}

class _InfoAppMessagesListState extends State<InfoAppMessagesList> {
  final GlobalKey _initialMessageKey = GlobalKey();
  bool _scrollScheduled = false;

  Stream<QuerySnapshot<Map<String, dynamic>>> _messagesStream() {
    return FirebaseFirestore.instance.collection('InfoChats').doc(widget.infoChatId).collection('messages').orderBy('sent', descending: false).snapshots();
  }

  @override
  void didUpdateWidget(covariant InfoAppMessagesList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialMessageId != widget.initialMessageId || oldWidget.infoChatId != widget.infoChatId) {
      _scrollScheduled = false;
    }
  }

  void _scrollToInitialMessage() {
    if (_scrollScheduled || widget.initialMessageId == null) return;

    _scrollScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = _initialMessageKey.currentContext;

      if (targetContext == null) return;

      Scrollable.ensureVisible(targetContext, duration: const Duration(milliseconds: 450), curve: Curves.easeInOut, alignment: 0.15);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _messagesStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Не удалось загрузить публикации')));
        }

        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return Padding(padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(colorsController.getColor(colorsController.selectedColorScheme.value)), strokeWidth: 3),
            ),
          );
        }

        final documents = snapshot.data?.docs ?? [];

        final messages = documents.map((document) {
          return MessageModel.fromJson(document.data(), id: document.id);
        }).toList();

        final visibleMessages = messages.where((message) {
          if (message.type == MessageType.survey) {
            return message.survey != null;
          }

          final isMedia = message.type == MessageType.image || message.type == MessageType.video;

          return isMedia && message.infoCard != null;
        }).toList();

        final initialMessageExists = visibleMessages.any((message) => message.id == widget.initialMessageId);

        if (initialMessageExists) {
          _scrollToInitialMessage();
        }

        if (visibleMessages.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 50),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: visibleMessages.map((message) {
              final isInitialMessage = message.id == widget.initialMessageId;

              return Padding(
                key: isInitialMessage ? _initialMessageKey : null,
                padding: const EdgeInsets.only(bottom: 12),
                child: Align(alignment: Alignment.centerLeft, child: _buildMessage(message)),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildMessage(MessageModel message) {
    if (message.type == MessageType.survey) {
      return InfoSurveyMessage(infoChatId: widget.infoChatId, message: message, width: AppKeys.messageWidth);
    }

    if (message.type == MessageType.image || message.type == MessageType.video) {
      return _buildInfoAppMessage(message);
    }

    return const SizedBox.shrink();
  }

  Widget _buildInfoAppMessage(MessageModel message) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            MessageBubble(
              message: message,
              type: MessageBubbleType.sender,
              isWebOrWindows: false,
              isPressed: false,
              onSecondaryTap: () {},
              showMetaCheck: false,
              showMetaInsideContent: true,
              contentPadding: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.zero,
                child: InfoAppMessageCard(
                  message: message,
                  onInternalAction: () {
                    switch (message.infoCard?.actionValue) {
                      case 'calls':
                        Navigator.of(context).pop();
                        widget.onNavigateToTab?.call(3);
                        break;
                      default:
                        break;
                    }
                  },
                ),
              ),
            ),
            Positioned(
              top: 5.5,
              left: 7,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..scaleByDouble(-1.0, 1.0, 1.0, 1.0),
                child: CustomPaint(
                  size: const Size(10, 10),
                  painter: TrianglePainter(
                    fillColor: context.isDarkMode ? ChatifyColors.popupColorDark : ChatifyColors.lightGrey,
                    borderColor: context.isDarkMode ? ChatifyColors.mildNight : ChatifyColors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
