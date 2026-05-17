import 'package:cloud_firestore/cloud_firestore.dart';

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
}
