import '../../../core/enums/global_search_result_type.dart';

class GlobalSearchResultModel {
  final String id;
  final String name;
  final String? subtitle;
  final String? avatarUrl;
  final GlobalSearchResultType type;

  const GlobalSearchResultModel({
    required this.id,
    required this.name,
    required this.type,
    this.subtitle,
    this.avatarUrl,
  });

  factory GlobalSearchResultModel.fromJson(Map<String, dynamic> json) {
    final type = switch (json['type']) {
      'user' => GlobalSearchResultType.user,
      'group' => GlobalSearchResultType.group,
      'channel' => GlobalSearchResultType.channel,
      'bot' => GlobalSearchResultType.bot,
      _ => throw FormatException('Unknown search result type: ${json['type']}'),
    };

    return GlobalSearchResultModel(
      id: json['targetId'] as String,
      name: json['name'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      type: type,
    );
  }
}
