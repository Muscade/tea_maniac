import {HttpsError} from 'firebase-functions/v2/https';
import {db} from './firebase_admin';

export async function requireAdmin(uid: string | undefined): Promise<void> {
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Authentication required');
  }
  const snap = await db.collection('admins').doc(uid).get();
  if (!snap.exists) {
    throw new HttpsError('permission-denied', 'Admin access required');
  }
}
