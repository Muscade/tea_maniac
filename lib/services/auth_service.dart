import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // Creates or updates /users/{uid} document on sign-in.
  // Source of truth for admin status is /admins/{uid}; sync /users/.role with it.
  Future<void> ensureUserDocument(User user) async {
    final ref = _firestore.collection('users').doc(user.uid);
    final snap = await ref.get();
    final role = (await isAdmin(user.uid)) ? 'admin' : 'viewer';
    if (!snap.exists) {
      await ref.set({
        'email': user.email ?? '',
        'displayName': user.displayName ?? user.email ?? user.uid,
        'role': role,
        'isActive': true,
        'unreadProposalCount': 0,
      });
    } else {
      await ref.set({
        'email': user.email ?? '',
        'displayName': user.displayName ?? user.email ?? user.uid,
        'role': role,
      }, SetOptions(merge: true));
    }
  }

  // Admin check: document existence in /admins/{uid} (MVP; Custom Claims in v1.1)
  Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _firestore.doc('admins/$uid').get();
      return doc.exists;
    } on FirebaseException catch (_) {
      return false;
    }
  }
}
