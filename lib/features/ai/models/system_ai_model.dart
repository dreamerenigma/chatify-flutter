class SystemAIModel {
  final String id;
  final String name;
  final String description;
  final String shortDescription;
  final String avatar;
  final String type;
  final String category;
  final String welcomeMessage;
  final bool isEnabled;
  final bool isFeatured;
  final bool isPremium;
  final String modelId;
  final List<String> capabilities;
  final int sortOrder;

  const SystemAIModel({
    required this.id,
    required this.name,
    required this.description,
    required this.shortDescription,
    required this.avatar,
    required this.type,
    required this.category,
    required this.isEnabled,
    required this.isFeatured,
    required this.isPremium,
    required this.modelId,
    required this.capabilities,
    required this.welcomeMessage,
    required this.sortOrder,
  });

  factory SystemAIModel.fromJson(Map<String, dynamic> json) {
    return SystemAIModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      shortDescription: json['shortDescription'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      type: json['type'] as String? ?? '',
      category: json['category'] as String? ?? '',
      welcomeMessage: json['welcomeMessage'] as String? ?? '',
      isEnabled: json['isEnabled'] as bool? ?? true,
      isFeatured: json['isFeatured'] as bool? ?? false,
      isPremium: json['isPremium'] as bool? ?? false,
      modelId: json['modelId'] as String? ?? '',
      capabilities: (json['capabilities'] as List<dynamic>?)?.whereType<String>().toList() ?? [],
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'shortDescription': shortDescription,
      'avatar': avatar,
      'type': type,
      'category': category,
      'welcomeMessage': welcomeMessage,
      'isEnabled': isEnabled,
      'isFeatured': isFeatured,
      'isPremium': isPremium,
      'modelId': modelId,
      'capabilities': capabilities,
      'sortOrder': sortOrder,
    };
  }

  SystemAIModel copyWith({
    String? id,
    String? name,
    String? description,
    String? shortDescription,
    String? avatar,
    String? type,
    String? category,
    String? welcomeMessage,
    bool? isEnabled,
    bool? isFeatured,
    bool? isPremium,
    String? modelId,
    List<String>? capabilities,
    int? sortOrder,
  }) {
    return SystemAIModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      avatar: avatar ?? this.avatar,
      type: type ?? this.type,
      category: category ?? this.category,
      welcomeMessage: welcomeMessage ?? this.welcomeMessage,
      isEnabled: isEnabled ?? this.isEnabled,
      isFeatured: isFeatured ?? this.isFeatured,
      isPremium: isPremium ?? this.isPremium,
      modelId: modelId ?? this.modelId,
      capabilities: capabilities ?? this.capabilities,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
