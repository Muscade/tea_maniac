class Tag {
  const Tag({
    required this.id,
    required this.name,
    this.colorHex,
  });

  final String id;
  final String name;
  final String? colorHex;

  factory Tag.fromJson(String id, Map<String, dynamic> json) => Tag(
        id: id,
        name: json['name'] as String? ?? '',
        colorHex: json['colorHex'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'colorHex': colorHex,
      };

  Tag copyWith({
    String? id,
    String? name,
    String? colorHex,
  }) =>
      Tag(
        id: id ?? this.id,
        name: name ?? this.name,
        colorHex: colorHex ?? this.colorHex,
      );
}
