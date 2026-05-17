enum AutoFillConfidence { high, medium, low }

class AutoFillResult {
  const AutoFillResult({
    this.name,
    this.brand,
    this.teaType,
    this.country,
    this.tags = const [],
    this.notes,
    this.confidence = AutoFillConfidence.low,
  });

  final String? name;
  final String? brand;
  final String? teaType;
  final String? country;
  final List<String> tags;
  final String? notes;
  final AutoFillConfidence confidence;

  factory AutoFillResult.fromJson(Map<String, dynamic> json) {
    AutoFillConfidence conf;
    switch (json['confidence'] as String?) {
      case 'high':
        conf = AutoFillConfidence.high;
      case 'medium':
        conf = AutoFillConfidence.medium;
      default:
        conf = AutoFillConfidence.low;
    }
    return AutoFillResult(
      name: json['name'] as String?,
      brand: json['brand'] as String?,
      teaType: json['teaType'] as String?,
      country: json['country'] as String?,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      notes: json['notes'] as String?,
      confidence: conf,
    );
  }

  AutoFillResult copyWith({
    String? name,
    String? brand,
    String? teaType,
    String? country,
    List<String>? tags,
    String? notes,
    AutoFillConfidence? confidence,
  }) {
    return AutoFillResult(
      name: name ?? this.name,
      brand: brand ?? this.brand,
      teaType: teaType ?? this.teaType,
      country: country ?? this.country,
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      confidence: confidence ?? this.confidence,
    );
  }
}
