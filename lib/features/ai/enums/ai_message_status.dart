enum AiMessageStatus {
  pending,
  processing,
  completed,
  failed;

  static AiMessageStatus fromString(String? value) {
    return AiMessageStatus.values.firstWhere((status) => status.name.toUpperCase() == value?.toUpperCase(), orElse: () => AiMessageStatus.completed);
  }

  String toJson() => name.toUpperCase();

  bool get isLoading => this == AiMessageStatus.pending || this == AiMessageStatus.processing;
  bool get isFinished => this == AiMessageStatus.completed || this == AiMessageStatus.failed;
}
