class AiGenerationConfig {
  /// Креативность ответа. Обычно от 0.0 до 2.0.
  final double temperature;

  /// Вероятностный порог выбора токенов.
  final double topP;

  /// Максимальное количество генерируемых токенов.
  final int maxTokens;

  /// Штраф за повторное использование токенов.
  final double frequencyPenalty;

  /// Штраф за появление уже использованных тем.
  final double presencePenalty;

  /// Последовательности, при появлении которых генерация остановится.
  final List<String> stopSequences;

  /// Использовать потоковую генерацию ответа.
  final bool stream;

  const AiGenerationConfig({
    this.temperature = 0.7,
    this.topP = 1.0,
    this.maxTokens = 2048,
    this.frequencyPenalty = 0.0,
    this.presencePenalty = 0.0,
    this.stopSequences = const [],
    this.stream = true,
  })  : assert(temperature >= 0.0 && temperature <= 2.0),
        assert(topP > 0.0 && topP <= 1.0),
        assert(maxTokens > 0),
        assert(frequencyPenalty >= -2.0 && frequencyPenalty <= 2.0),
        assert(presencePenalty >= -2.0 && presencePenalty <= 2.0);

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'topP': topP,
      'maxTokens': maxTokens,
      'frequencyPenalty': frequencyPenalty,
      'presencePenalty': presencePenalty,
      'stopSequences': stopSequences,
      'stream': stream,
    };
  }

  factory AiGenerationConfig.fromJson(Map<String, dynamic> json) {
    return AiGenerationConfig(
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
      topP: (json['topP'] as num?)?.toDouble() ?? 1.0,
      maxTokens: (json['maxTokens'] as num?)?.toInt() ?? 2048,
      frequencyPenalty: (json['frequencyPenalty'] as num?)?.toDouble() ?? 0.0,
      presencePenalty: (json['presencePenalty'] as num?)?.toDouble() ?? 0.0,
      stopSequences: List<String>.from(json['stopSequences'] ?? const []),
      stream: json['stream'] as bool? ?? true,
    );
  }

  AiGenerationConfig copyWith({
    double? temperature,
    double? topP,
    int? maxTokens,
    double? frequencyPenalty,
    double? presencePenalty,
    List<String>? stopSequences,
    bool? stream,
  }) {
    return AiGenerationConfig(
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      maxTokens: maxTokens ?? this.maxTokens,
      frequencyPenalty: frequencyPenalty ?? this.frequencyPenalty,
      presencePenalty: presencePenalty ?? this.presencePenalty,
      stopSequences: stopSequences ?? this.stopSequences,
      stream: stream ?? this.stream,
    );
  }
}
