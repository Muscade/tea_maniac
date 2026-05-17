import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/tea_bag.dart';
import 'storage_service.dart';

class TeaBagService {
  TeaBagService({
    FirebaseFirestore? firestore,
    StorageService? storage,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? StorageService();

  final FirebaseFirestore _db;
  final StorageService _storage;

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

  // ---------------------------------------------------------------------------
  // T035: add new tea bag (photo upload → Firestore write)
  // ---------------------------------------------------------------------------
  Future<TeaBag> add(TeaBag tea, {File? photo}) async {
    final docRef = _col.doc();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
    final now = DateTime.now();

    String? imageUrl;
    if (photo != null) {
      imageUrl = await _storage.uploadPhoto(photo, docRef.id);
    }

    final saved = tea.copyWith(
      id: docRef.id,
      imageUrl: imageUrl ?? tea.imageUrl,
      searchTokens: buildSearchTokens(tea),
      createdAt: now,
      updatedAt: now,
      createdBy: uid,
    );

    await docRef.set(saved.toJson());
    return saved;
  }

  // ---------------------------------------------------------------------------
  // T040: update existing tea bag
  // ---------------------------------------------------------------------------
  Future<TeaBag> update(TeaBag tea, {File? newPhoto}) async {
    String? imageUrl = tea.imageUrl;
    if (newPhoto != null) {
      imageUrl = await _storage.uploadPhoto(newPhoto, tea.id);
    }

    final updated = tea.copyWith(
      imageUrl: imageUrl,
      searchTokens: buildSearchTokens(tea),
      updatedAt: DateTime.now(),
    );

    await _col.doc(tea.id).update(updated.toJson());
    return updated;
  }

  // ---------------------------------------------------------------------------
  // T041: delete tea bag + Storage file
  // ---------------------------------------------------------------------------
  Future<void> delete(String teaBagId) async {
    await _col.doc(teaBagId).delete();
    try {
      await FirebaseStorage.instance
          .ref('tea_bags/$teaBagId/main.jpg')
          .delete();
    } catch (_) {
      // Ignore Storage 404 — file may not exist
    }
  }

  // ---------------------------------------------------------------------------
  // getById: single document fetch (used by DetailScreen)
  // ---------------------------------------------------------------------------
  Future<TeaBag?> getById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return TeaBag.fromJson(doc.id, doc.data()!);
  }

  static List<String> _tokenize(String s) => s
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((t) => t.length > 1)
      .toList();
}
