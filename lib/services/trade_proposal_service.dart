import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/trade_proposal.dart';

class TradeProposalService {
  TradeProposalService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<void> submit(TradeProposal proposal) async {
    await _db.collection('trade_proposals').add(proposal.toJson());
  }

  Stream<List<TradeProposal>> getAll() {
    return _db
        .collection('trade_proposals')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TradeProposal.fromJson(doc.id, doc.data()))
            .toList());
  }

  Stream<List<TradeProposal>> getForUser(String uid) {
    return _db
        .collection('trade_proposals')
        .where('fromUserId', isEqualTo: uid)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TradeProposal.fromJson(doc.id, doc.data()))
            .toList());
  }

  Future<void> updateStatus(
    String proposalId,
    TradeProposalStatus status, {
    String? adminReply,
  }) async {
    await _db.collection('trade_proposals').doc(proposalId).set(
      {
        'status': status.name,
        'adminReply': adminReply,
        'readByAdmin': true,
        'updatedAt': Timestamp.now(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> markRead(String proposalId) async {
    await _db.collection('trade_proposals').doc(proposalId).set(
      {'readByAdmin': true},
      SetOptions(merge: true),
    );
  }
}

final tradeProposalServiceProvider = Provider<TradeProposalService>(
  (_) => TradeProposalService(),
);
