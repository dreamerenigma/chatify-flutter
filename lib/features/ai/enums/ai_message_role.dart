enum AiMessageRole {
  system,
  user,
  assistant,
  tool;

  static AiMessageRole fromString(String? value) {
    return AiMessageRole.values.firstWhere((role) => role.name.toUpperCase() == value?.toUpperCase(), orElse: () => AiMessageRole.assistant);
  }

  String toJson() => name.toUpperCase();
}