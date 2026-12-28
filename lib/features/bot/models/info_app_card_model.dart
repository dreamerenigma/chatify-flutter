class InfoAppCardModel {
  final String title;
  final String description;
  final String buttonText;
  final String actionType;
  final String? actionValue;

  const InfoAppCardModel({
    required this.title,
    required this.description,
    required this.buttonText,
    required this.actionType,
    this.actionValue,
  });

  factory InfoAppCardModel.fromJson(Map<String, dynamic> json) {
    return InfoAppCardModel(
      title: json['title']?.toString() ?? 'Chatify',
      description: json['description']?.toString() ?? '',
      buttonText: json['buttonText']?.toString() ?? '',
      actionType: json['actionType']?.toString() ?? 'none',
      actionValue: json['actionValue']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'buttonText': buttonText,
      'actionType': actionType,
      'actionValue': actionValue,
    };
  }
}
