import 'dart:developer';
import 'package:chatify/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:material_ui/material_ui.dart';
import '../../models/system_ai_model.dart';
import '../cards/ai_assistant_card.dart';

class AiAssistantList extends StatelessWidget {
  final List<SystemAIModel> assistants;
  final ValueChanged<SystemAIModel> onAssistantSelected;
  final Map<String, DateTime> lastMessageTimes;

  const AiAssistantList({
    super.key,
    required this.assistants,
    required this.onAssistantSelected,
    required this.lastMessageTimes,
  });

  @override
  Widget build(BuildContext context) {
    final sortedAssistants = assistants.toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    if (sortedAssistants.isEmpty) {
      return const SizedBox.shrink();
    }

    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: sortedAssistants.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final assistant = sortedAssistants[index];

          log('[AI ASSISTANT LIST] ''${assistant.name} ''| ID: ${assistant.id} ' '| Time: ${lastMessageTimes[assistant.id]}');

          return AiAssistantCard(assistant: assistant, onTap: () => onAssistantSelected(assistant), lastMessageAt: lastMessageTimes[assistant.id]);
        },
      ),
    );
  }
}
