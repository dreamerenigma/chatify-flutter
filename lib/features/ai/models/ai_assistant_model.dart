class AiAssistantModel {
  final String id;
  final String name;
  final String username;
  final String description;
  final String? avatar;
  final String type;
  final List<String> capabilities;
  final bool isActive;
  final bool isFeatured;
  final int sortOrder;

  const AiAssistantModel({
    required this.id,
    required this.name,
    required this.username,
    required this.description,
    this.avatar,
    required this.type,
    this.capabilities = const [],
    this.isActive = true,
    this.isFeatured = false,
    this.sortOrder = 0,
  });
}
