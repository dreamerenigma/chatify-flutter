import 'dart:io';
import 'package:chatify/utils/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:intl/intl.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../personalization/widgets/dialogs/light_dialog.dart';
import '../../models/system_ai_model.dart';
import '../icons/assistant_ai_animated_icon.dart';

class AiAssistantCard extends StatefulWidget {
  final SystemAIModel assistant;
  final VoidCallback onTap;
  final DateTime? lastMessageAt;

  const AiAssistantCard({
    super.key,
    required this.assistant,
    required this.onTap,
    this.lastMessageAt,
  });

  @override
  State<AiAssistantCard> createState() => _AiAssistantCardState();
}

class _AiAssistantCardState extends State<AiAssistantCard> {
  String formatChatTime(DateTime dateTime) {
    final now = DateTime.now();
    final localDate = dateTime.toLocal();
    final difference = now.difference(localDate);

    if (difference.inMinutes < 1) {
      return 'Сейчас';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes} мин.';
    }

    if (now.year == localDate.year && now.month == localDate.month && now.day == localDate.day) {
      return DateFormat('HH:mm').format(localDate);
    }

    return DateFormat('dd.MM.yyyy').format(localDate);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(left: Platform.isWindows ? 16 : 8, right: Platform.isWindows ? 15 : 8, bottom: 6),
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: colorsController.getColor(colorsController.selectedColorScheme.value).withAlpha((0.1 * 255).toInt()),
      child: GestureDetector(
        onLongPress: () {},
        onSecondaryTapDown: (details) {},
        onLongPressUp: () {},
        child: Ink(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), color: context.isDarkMode ? ChatifyColors.blackGrey : ChatifyColors.lightBackground),
          child: InkWell(
            mouseCursor: SystemMouseCursors.basic,
            borderRadius: BorderRadius.circular(15),
            splashFactory: NoSplash.splashFactory,
            splashColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            highlightColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            hoverColor: context.isDarkMode ? ChatifyColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : ChatifyColors.grey,
            onTap: () {
              widget.onTap();
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: widget.assistant.avatar.isNotEmpty
                        ? Image.network(widget.assistant.avatar, fit: BoxFit.cover, errorBuilder: (_, _, _) => AssistantAiAnimatedIcon(size: 30))
                        : AssistantAiAnimatedIcon(size: 30),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.assistant.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                              ),
                            ),
                            if (widget.lastMessageAt != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                formatChatTime(widget.lastMessageAt!),
                                style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeLm, fontWeight: FontWeight.w400),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.assistant.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: ChatifyColors.darkGrey, fontSize: ChatifySizes.fontSizeSm, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
