import 'package:chatify/features/bot/models/info_app_card_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../api/apis.dart';
import '../../../core/enums/ai_generation_status_type.dart';
import '../../../core/enums/call_status_type.dart';
import '../../../core/enums/call_type.dart';
import '../../../core/enums/message_sender_role_type.dart';
import '../../../core/enums/message_type.dart';
import '../../survey/models/survey_model.dart';
import 'event_model.dart';
import 'location_model.dart';
import 'mention_data_model.dart';

class MessageModel {
  late final String id;
  late final String toId;
  late final String msg;
  late final String read;
  late final String fromId;
  late final Timestamp sent;
  late final MessageType type;
  late final CallType? callType;
  late final CallStatusType? callStatus;
  late final String? documentName;
  late final String? fileSize;
  late final String? replyToMessageId;
  late final List<String> deletedBy;
  late final List<MentionDataModel> mentions;
  late final Map<String, List<String>> reactions;
  late final DateTime? deletedAt;
  late final int? audioDuration;
  late final int? videoDuration;
  late final int? documentPagesCount;
  late final int? fileSizeBytes;
  late final SurveyModel? survey;
  late final EventModel? event;
  late final LocationModel? location;
  late final InfoAppCardModel? infoCard;
  late final String? caption;
  late final String? uploadStatus;
  late final String? localPath;
  late final List<double> waveform;
  late final List<String> mediaPaths;
  late final String? conversationId;
  late final String? assistantId;
  late final String? miniAppId;
  late final String? miniAppInstanceId;
  late final String? aiModel;
  late final MessageSenderRoleType? senderRole;
  late final AiGenerationStatusType? generationStatus;
  late final Map<String, dynamic>? aiMetadata;


  MessageModel({
    required this.id,
    required this.toId,
    required this.msg,
    required this.read,
    required this.type,
    this.callType,
    this.callStatus,
    required this.fromId,
    required this.sent,
    this.documentName,
    this.fileSize,
    this.replyToMessageId,
    required this.deletedBy,
    required this.mentions,
    required this.reactions,
    required this.deletedAt,
    this.audioDuration,
    this.videoDuration,
    this.documentPagesCount,
    this.fileSizeBytes,
    this.survey,
    this.event,
    this.location,
    this.caption,
    this.uploadStatus,
    this.localPath,
    this.waveform = const [],
    this.mediaPaths = const [],
    this.conversationId,
    this.assistantId,
    this.miniAppId,
    this.miniAppInstanceId,
    this.senderRole,
    this.generationStatus,
    this.aiModel,
    this.aiMetadata,
    this.infoCard,
  });

  MessageModel.fromJson(Map<String, dynamic> json, {required this.id}) {
    toId = json['toId'].toString();
    msg = json['msg'].toString();
    caption = json['caption']?.toString();
    uploadStatus = json['uploadStatus']?.toString();
    localPath = null;
    mediaPaths = (json['mediaPaths'] as List<dynamic>?)?.map((path) => path.toString()).where((path) => path.isNotEmpty).toList() ?? [];
    read = json['read'].toString();
    fromId = json['fromId'].toString();
    conversationId = json['conversationId']?.toString();
    assistantId = json['assistantId']?.toString();
    miniAppId = json['miniAppId']?.toString();
    miniAppInstanceId = json['miniAppInstanceId']?.toString();
    senderRole = MessageSenderRoleType.values.where((role) => role.name == json['senderRole']).firstOrNull;
    generationStatus = AiGenerationStatusType.values.where((status) => status.name == json['generationStatus']).firstOrNull;
    aiModel = json['aiModel']?.toString();

    final metadata = json['aiMetadata'];

    aiMetadata = metadata is Map ? Map<String, dynamic>.from(metadata) : null;

    switch (json['type'].toString()) {
      case 'image':
        type = MessageType.image;
        break;
      case 'gif':
        type = MessageType.gif;
        break;
      case 'video':
        type = MessageType.video;
        break;
      case 'videoMessage':
        type = MessageType.videoMessage;
        break;
      case 'survey':
        type = MessageType.survey;
        break;
      case 'event':
        type = MessageType.event;
        break;
      case 'location':
        type = MessageType.location;
        break;
      case 'contact':
        type = MessageType.contact;
        break;
      case 'audio':
        type = MessageType.audio;
        break;
      case 'voice':
        type = MessageType.voice;
        break;
      case 'document':
        type = MessageType.document;
        break;
      case 'sticker':
        type = MessageType.sticker;
        break;
      case 'call':
        type = MessageType.call;
        break;
      case 'miniApp':
        type = MessageType.miniApp;
        break;
      default:
        type = MessageType.text;
    }

    final sentValue = json['sent'];

    if (sentValue is Timestamp) {
      sent = sentValue;
    } else if (sentValue is String) {
      final milliseconds = int.tryParse(sentValue);

      if (milliseconds != null) {
        sent = Timestamp.fromMillisecondsSinceEpoch(milliseconds);
      } else {
        sent = Timestamp.now();
      }
    } else if (sentValue is int) {
      sent = Timestamp.fromMillisecondsSinceEpoch(sentValue);
    } else {
      sent = Timestamp.now();
    }

    documentName = json['documentName'] as String?;
    fileSize = json['fileSize'] as String?;

    final fileSizeBytesValue = json['fileSizeBytes'];

    fileSizeBytes = fileSizeBytesValue is num ? fileSizeBytesValue.toInt() : int.tryParse(fileSizeBytesValue?.toString() ?? '');

    replyToMessageId = json['replyToMessageId']?.toString();
    deletedBy = List<String>.from(json['deletedBy'] ?? []);
    mentions = (json['mentions'] as List<dynamic>? ?? []).map((e) => MentionDataModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    waveform = (json['waveform'] as List<dynamic>?)?.map((value) => (value as num).toDouble()).toList() ?? const [];

    final reactionsJson = json['reactions'];

    if (reactionsJson is Map) {
      reactions = reactionsJson.map((key, value) {
        if (value is List) {
          return MapEntry(key.toString(), value.map((e) => e.toString()).toList());
        }

        if (value is String) {
          return MapEntry(key.toString(), [value]);
        }

        return MapEntry(key.toString(), <String>[]);
      });
    } else {
      reactions = {};
    }

    deletedAt = json['deletedAt'] != null ? DateTime.tryParse(json['deletedAt'].toString()) : null;

    final audioDurationValue = json['audioDuration'];

    if (audioDurationValue is int) {
      audioDuration = audioDurationValue;
    } else if (audioDurationValue is num) {
      audioDuration = audioDurationValue.toInt();
    } else {
      audioDuration = int.tryParse(audioDurationValue?.toString() ?? '');
    }

    final videoDurationValue = json['videoDuration'];

    if (videoDurationValue is int) {
      videoDuration = videoDurationValue;
    } else if (videoDurationValue is num) {
      videoDuration = videoDurationValue.toInt();
    } else {
      videoDuration = int.tryParse(videoDurationValue?.toString() ?? '');
    }

    final pages = json['documentPagesCount'];

    documentPagesCount = pages is int ? pages : int.tryParse(pages?.toString() ?? '');

    final surveyJson = json['survey'];

    if (surveyJson is Map) {
      survey = SurveyModel.fromJson(Map<String, dynamic>.from(surveyJson));
    } else {
      survey = null;
    }

    final eventJson = json['event'];

    if (eventJson is Map) {
      event = EventModel.fromJson(Map<String, dynamic>.from(eventJson));
    } else {
      event = null;
    }

    final locationJson = json['location'];

    if (locationJson is Map) {
      location = LocationModel.fromJson(Map<String, dynamic>.from(locationJson));
    } else {
      location = null;
    }

    final infoCardJson = json['infoCard'];

    if (infoCardJson is Map) {
      infoCard = InfoAppCardModel.fromJson(Map<String, dynamic>.from(infoCardJson));
    } else {
      infoCard = null;
    }

    final callTypeValue = json['callType'];

    if (callTypeValue == 'audio') {
      callType = CallType.audio;
    } else if (callTypeValue == 'video') {
      callType = CallType.video;
    } else {
      callType = null;
    }

    final callStatusValue = json['callStatus'];

    switch (callStatusValue) {
      case 'answered':
        callStatus = CallStatusType.answered;
        break;
      case 'missed':
        callStatus = CallStatusType.missed;
        break;
      case 'noAnswer':
        callStatus = CallStatusType.noAnswer;
        break;
      default:
        callStatus = null;
    }
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['toId'] = toId;
    data['msg'] = msg;
    if (caption != null && caption!.trim().isNotEmpty) {
      data['caption'] = caption;
    }
    data['read'] = read;
    data['type'] = type.name;
    data['fromId'] = fromId;
    data['sent'] = sent;
    data['deletedBy'] = deletedBy;
    data['mentions'] = mentions.map((mention) => mention.toJson()).toList();

    if (callType != null) {
      data['callType'] = callType!.name;
    }
    if (callStatus != null) {
      data['callStatus'] = callStatus!.name;
    }
    if (documentName != null) {
      data['documentName'] = documentName;
    }
    if (fileSize != null) {
      data['fileSize'] = fileSize;
    }
    if (fileSizeBytes != null) {
      data['fileSizeBytes'] = fileSizeBytes;
    }
    if (replyToMessageId != null) {
      data['replyToMessageId'] = replyToMessageId;
    }
    if (reactions.isNotEmpty) {
      data['reactions'] = reactions;
    }
    if (deletedAt != null) {
      data['deletedAt'] = deletedAt!.toIso8601String();
    }
    if (audioDuration != null) {
      data['audioDuration'] = audioDuration;
    }
    if (videoDuration != null) {
      data['videoDuration'] = videoDuration;
    }
    if (documentPagesCount != null) {
      data['documentPagesCount'] = documentPagesCount;
    }
    if (survey != null) {
      data['survey'] = survey!.toJson();
    }
    if (event != null) {
      data['event'] = event!.toJson();
    }
    if (location != null) {
      data['location'] = location!.toJson();
    }
    if (infoCard != null) {
      data['infoCard'] = infoCard!.toJson();
    }
    if (uploadStatus != null) {
      data['uploadStatus'] = uploadStatus;
    }
    if (waveform.isNotEmpty) {
      data['waveform'] = waveform;
    }
    if (mediaPaths.isNotEmpty) {
      data['mediaPaths'] = mediaPaths;
    }
    if (conversationId != null) {
      data['conversationId'] = conversationId;
    }
    if (assistantId != null) {
      data['assistantId'] = assistantId;
    }
    if (miniAppId != null) {
      data['miniAppId'] = miniAppId;
    }
    if (miniAppInstanceId != null) {
      data['miniAppInstanceId'] = miniAppInstanceId;
    }
    if (senderRole != null) {
      data['senderRole'] = senderRole!.name;
    }
    if (generationStatus != null) {
      data['generationStatus'] = generationStatus!.name;
    }
    if (aiModel != null) {
      data['aiModel'] = aiModel;
    }
    if (aiMetadata != null && aiMetadata!.isNotEmpty) {
      data['aiMetadata'] = aiMetadata;
    }

    return data;
  }

  bool get isMe => fromId == APIs.user.uid;
  bool get isAiMessage => assistantId != null || conversationId != null;
  bool get isAssistantMessage => senderRole == MessageSenderRoleType.assistant;
  bool get isAiGenerating => generationStatus == AiGenerationStatusType.generating;
  bool get isAiGenerationFailed => generationStatus == AiGenerationStatusType.failed;
}
