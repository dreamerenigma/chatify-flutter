import 'package:chatify/api/apis.dart';
import 'package:chatify/features/chat/models/message_model.dart';
import 'package:chatify/features/survey/models/survey_votes_source_model.dart';
import 'package:chatify/features/survey/widgets/cards/survey_message_card.dart';
import 'package:material_ui/material_ui.dart';

class InfoSurveyMessage extends StatelessWidget {
  final String infoChatId;
  final MessageModel message;
  final double width;

  const InfoSurveyMessage({
    super.key,
    required this.infoChatId,
    required this.message,
    this.width = 320,
  });

  @override
  Widget build(BuildContext context) {
    final survey = message.survey;

    if (survey == null) {
      return const SizedBox.shrink();
    }

    return SurveyMessageCard(
      user: APIs.me,
      message: message,
      survey: survey,
      isMe: true,
      conversationId: infoChatId,
      votesSource: SurveyVotesSourceModel.infoChat(infoChatId: infoChatId, messageId: message.id),
      width: width,
    );
  }
}
