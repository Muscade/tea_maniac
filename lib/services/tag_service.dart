import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tag.dart';

class TagInUseException implements Exception {
  const TagInUseException(this.count);
  final int count;
}

class TagService {
  TagService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<Tag>> getAll() => _db
      .collection('tags')
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => Tag.fromJson(doc.id, doc.data()))
          .toList());

  Future<Tag> add(Tag tag) async {
    final ref = await _db.collection('tags').add(tag.toJson());
    return tag.copyWith(id: ref.id);
  }

  Future<void> update(Tag tag) async {
    await _db.collection('tags').doc(tag.id).set(
          tag.toJson(),
          SetOptions(merge: true),
        );
  }

  Future<void> delete(String id) async {
    final snap = await _db.collection('tags').doc(id).get();
    if (!snap.exists) return;

    final tagName = (snap.data()?['name'] as String?) ?? '';
    final usageSnap = await _db
        .collection('tea_bags')
        .where('tags', arrayContains: tagName)
        .get();

    if (usageSnap.docs.isNotEmpty) {
      throw TagInUseException(usageSnap.docs.length);
    }

    await _db.collection('tags').doc(id).delete();
  }
}

final tagServiceProvider = Provider<TagService>(
  (_) => TagService(),
);
