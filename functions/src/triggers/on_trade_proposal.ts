import {onDocumentCreated} from 'firebase-functions/v2/firestore';
import {FieldValue} from 'firebase-admin/firestore';
import {db} from '../utils/firebase_admin';

export const onTradeProposal = onDocumentCreated(
  '/trade_proposals/{proposalId}',
  async () => {
    const adminsSnap = await db.collection('admins').get();
    const updates = adminsSnap.docs.map((doc) =>
      db
        .collection('users')
        .doc(doc.id)
        .set({unreadProposalCount: FieldValue.increment(1)}, {merge: true})
    );
    await Promise.all(updates);
  }
);
