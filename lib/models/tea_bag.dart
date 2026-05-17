import 'package:cloud_firestore/cloud_firestore.dart';

enum TeaType {
  black,
  green,
  white,
  oolong,
  puErh,
  herbal,
  fruit,
  rooibos,
  other;

  static TeaType fromString(String s) => switch (s) {
        'black' => black,
        'green' => green,
        'white' => white,
        'oolong' => oolong,
        'pu_erh' => puErh,
        'herbal' => herbal,
        'fruit' => fruit,
        'rooibos' => rooibos,
        _ => other,
      };

  String toJson() => switch (this) {
        puErh => 'pu_erh',
        _ => name,
      };
}

class TeaBagAcquisition {
  const TeaBagAcquisition({this.source, this.date});

  final String? source;
  final DateTime? date;

  factory TeaBagAcquisition.fromJson(Map<String, dynamic> json) =>
      TeaBagAcquisition(
        source: json['source'] as String?,
        date: (json['date'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toJson() => {
        'source': source,
        'date': date != null ? Timestamp.fromDate(date!) : null,
      };

  TeaBagAcquisition copyWith({String? source, DateTime? date}) =>
      TeaBagAcquisition(
        source: source ?? this.source,
        date: date ?? this.date,
      );
}

class TeaBagRatings {
  const TeaBagRatings({
    this.packaging,
    this.taste,
    this.tasted = false,
  });

  final int? packaging; // 1–5
  final int? taste;     // 1–5
  final bool tasted;

  factory TeaBagRatings.fromJson(Map<String, dynamic> json) => TeaBagRatings(
        packaging: json['packaging'] as int?,
        taste: json['taste'] as int?,
        tasted: (json['tasted'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'packaging': packaging,
        'taste': taste,
        'tasted': tasted,
      };

  TeaBagRatings copyWith({int? packaging, int? taste, bool? tasted}) =>
      TeaBagRatings(
        packaging: packaging ?? this.packaging,
        taste: taste ?? this.taste,
        tasted: tasted ?? this.tasted,
      );
}

class TeaBag {
  const TeaBag({
    required this.id,
    required this.name,
    required this.brand,
    required this.teaType,
    required this.quantity,
    required this.tags,
    required this.searchTokens,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.ratings,
    required this.acquisition,
    this.variety,
    this.country,
    this.imageUrl,
    this.notes,
  });

  final String id;
  final String name;
  final String brand;
  final TeaType teaType;
  final String? variety;
  final String? country;
  final String? imageUrl;
  final int quantity;
  final TeaBagAcquisition acquisition;
  final TeaBagRatings ratings;
  final List<String> tags;
  final String? notes;
  final List<String> searchTokens;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;

  factory TeaBag.fromJson(String id, Map<String, dynamic> json) => TeaBag(
        id: id,
        name: json['name'] as String,
        brand: json['brand'] as String,
        teaType: TeaType.fromString((json['teaType'] as String?) ?? 'other'),
        variety: json['variety'] as String?,
        country: json['country'] as String?,
        imageUrl: json['imageUrl'] as String?,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        acquisition: json['acquisition'] != null
            ? TeaBagAcquisition.fromJson(
                json['acquisition'] as Map<String, dynamic>)
            : const TeaBagAcquisition(),
        ratings: json['ratings'] != null
            ? TeaBagRatings.fromJson(json['ratings'] as Map<String, dynamic>)
            : const TeaBagRatings(),
        tags: List<String>.from((json['tags'] as List?) ?? []),
        notes: json['notes'] as String?,
        searchTokens:
            List<String>.from((json['searchTokens'] as List?) ?? []),
        createdAt: (json['createdAt'] as Timestamp).toDate(),
        updatedAt: (json['updatedAt'] as Timestamp).toDate(),
        createdBy: json['createdBy'] as String,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'brand': brand,
        'teaType': teaType.toJson(),
        'variety': variety,
        'country': country,
        'imageUrl': imageUrl,
        'quantity': quantity,
        'acquisition': acquisition.toJson(),
        'ratings': ratings.toJson(),
        'tags': tags,
        'notes': notes,
        'searchTokens': searchTokens,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'createdBy': createdBy,
      };

  TeaBag copyWith({
    String? id,
    String? name,
    String? brand,
    TeaType? teaType,
    String? variety,
    String? country,
    String? imageUrl,
    int? quantity,
    TeaBagAcquisition? acquisition,
    TeaBagRatings? ratings,
    List<String>? tags,
    String? notes,
    List<String>? searchTokens,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) =>
      TeaBag(
        id: id ?? this.id,
        name: name ?? this.name,
        brand: brand ?? this.brand,
        teaType: teaType ?? this.teaType,
        variety: variety ?? this.variety,
        country: country ?? this.country,
        imageUrl: imageUrl ?? this.imageUrl,
        quantity: quantity ?? this.quantity,
        acquisition: acquisition ?? this.acquisition,
        ratings: ratings ?? this.ratings,
        tags: tags ?? this.tags,
        notes: notes ?? this.notes,
        searchTokens: searchTokens ?? this.searchTokens,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        createdBy: createdBy ?? this.createdBy,
      );
}
