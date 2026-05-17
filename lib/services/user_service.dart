import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_providers.dart';
import '../models/app_user.dart';

class UserService {
  UserService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<AppUser>> getAll() {
    return _db
        .collection('users')
        .orderBy('email')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => AppUser.fromJson(doc.id, doc.data()))
            .toList());
  }

  Future<void> resetUnreadProposals(String uid) async {
    await _db.collection('users').doc(uid).set(
      {'unreadProposalCount': 0},
      SetOptions(merge: true),
    );
  }

  Stream<int> unreadProposalCount(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
          (snap) => (snap.data()?['unreadProposalCount'] as int?) ?? 0,
        );
  }
}

final userServiceProvider = Provider<UserService>((_) => UserService());

final unreadProposalCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(0);
  return ref.read(userServiceProvider).unreadProposalCount(user.uid);
});
