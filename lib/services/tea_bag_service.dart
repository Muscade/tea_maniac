import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tea_bag.dart';

class TeaBagService {
  TeaBagService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('tea_bags');

  // ---------------------------------------------------------------------------
  // T020: stream of full collection, newest first
  // ---------------------------------------------------------------------------
  Stream<List<TeaBag>> getCollection() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TeaBag.fromJson(doc.id, doc.data()))
            .toList());
  }

  // ---------------------------------------------------------------------------
  // T021: text search using searchTokens array
  // ---------------------------------------------------------------------------
  Future<List<TeaBag>> searchByTokens(String query) async {
    final tokens = _tokenize(query);
    if (tokens.isEmpty) return [];

    // Single-token query against Firestore
    final first = await _col
        .where('searchTokens', arrayContains: tokens.first)
        .get();

    var results = first.docs
        .map((doc) => TeaBag.fromJson(doc.id, doc.data()))
        .toList();

    // Intersect additional tokens client-side (acceptable for ≤ 500 items)
    for (final token in tokens.skip(1)) {
      results = results
          .where((t) => t.searchTokens.contains(token))
          .toList();
    }

    return results;
  }

  // ---------------------------------------------------------------------------
  // T022: build searchTokens from a TeaBag's text fields
  // ---------------------------------------------------------------------------
  static List<String> buildSearchTokens(TeaBag bag) {
    final tokens = <String>{};
    tokens.addAll(_tokenize(bag.brand));
    tokens.addAll(_tokenize(bag.name));
    if (bag.variety != null) tokens.addAll(_tokenize(bag.variety!));
    if (bag.country != null) tokens.addAll(_tokenize(bag.country!));
    tokens.addAll(bag.tags.map((t) => t.toLowerCase()));
    return tokens.toList();
  }

  static List<String> _tokenize(String s) => s
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((t) => t.length > 1)
      .toList();
}
