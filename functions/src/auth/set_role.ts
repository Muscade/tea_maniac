import {Timestamp} from 'firebase-admin/firestore';
import {onCall, HttpsError} from 'firebase-functions/v2/https';
import {requireAdmin} from '../utils/auth_helpers';
import {auth, db} from '../utils/firebase_admin';
import {SetRoleRequest} from '../types';

export const setUserRole = onCall(async (request) => {
  await requireAdmin(request.auth?.uid);

  const {targetUid, role} = request.data as SetRoleRequest;
  if (!targetUid || !role) {
    throw new HttpsError('invalid-argument', 'targetUid and role are required');
  }
  if (role !== 'admin' && role !== 'viewer') {
    throw new HttpsError('invalid-argument', 'role must be "admin" or "viewer"');
  }

  const userDocRef = db.collection('users').doc(targetUid);

  if (role === 'admin') {
    const user = await auth.getUser(targetUid);
    await Promise.all([
      db
        .collection('admins')
        .doc(targetUid)
        .set({uid: targetUid, email: user.email ?? '', createdAt: Timestamp.now()}),
      userDocRef.set({role: 'admin'}, {merge: true}),
    ]);
  } else {
    await Promise.all([
      db.collection('admins').doc(targetUid).delete(),
      userDocRef.set({role: 'viewer'}, {merge: true}),
    ]);
  }

  return {success: true};
});
