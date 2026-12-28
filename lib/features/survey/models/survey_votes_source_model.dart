import 'package:cloud_firestore/cloud_firestore.dart';

class SurveyVotesSourceModel {
  final CollectionReference<Map<String, dynamic>> votes;

  const SurveyVotesSourceModel({
    required this.votes,
  });

  factory SurveyVotesSourceModel.chat({required String conversationId, required String messageId}) {
    return SurveyVotesSourceModel(votes: FirebaseFirestore.instance.collection('Chats').doc(conversationId).collection('messages').doc(messageId).collection('votes'));
  }

  factory SurveyVotesSourceModel.infoChat({required String infoChatId, required String messageId}) {
    return SurveyVotesSourceModel(
      votes: FirebaseFirestore.instance.collection('InfoChats').doc(infoChatId).collection('messages').doc(messageId).collection('votes'),
    );
  }
}
