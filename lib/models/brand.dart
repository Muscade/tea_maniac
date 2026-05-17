class Brand {
  const Brand({
    required this.id,
    required this.name,
    this.country,
    this.website,
    this.notes,
  });

  final String id;
  final String name;
  final String? country;
  final String? website;
  final String? notes;

  factory Brand.fromJson(String id, Map<String, dynamic> json) => Brand(
        id: id,
        name: json['name'] as String? ?? '',
        country: json['country'] as String?,
        website: json['website'] as String?,
        notes: json['notes'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'country': country,
        'website': website,
        'notes': notes,
      };

  Brand copyWith({
    String? id,
    String? name,
    String? country,
    String? website,
    String? notes,
  }) =>
      Brand(
        id: id ?? this.id,
        name: name ?? this.name,
        country: country ?? this.country,
        website: website ?? this.website,
        notes: notes ?? this.notes,
      );
}
