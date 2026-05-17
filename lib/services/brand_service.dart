import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/brand.dart';

class BrandInUseException implements Exception {
  const BrandInUseException(this.count);
  final int count;
}

class BrandService {
  BrandService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<Brand>> getAll() => _db
      .collection('brands')
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => Brand.fromJson(doc.id, doc.data()))
          .toList());

  Future<Brand> add(Brand brand) async {
    final ref = await _db.collection('brands').add(brand.toJson());
    return brand.copyWith(id: ref.id);
  }

  Future<void> update(Brand brand) async {
    await _db.collection('brands').doc(brand.id).set(
          brand.toJson(),
          SetOptions(merge: true),
        );
  }

  Future<void> delete(String id) async {
    final snap = await _db.collection('brands').doc(id).get();
    if (!snap.exists) return;

    final brandName = (snap.data()?['name'] as String?) ?? '';
    final usageSnap = await _db
        .collection('tea_bags')
        .where('brand', isEqualTo: brandName)
        .get();

    if (usageSnap.docs.isNotEmpty) {
      throw BrandInUseException(usageSnap.docs.length);
    }

    await _db.collection('brands').doc(id).delete();
  }
}

final brandServiceProvider = Provider<BrandService>(
  (_) => BrandService(),
);
