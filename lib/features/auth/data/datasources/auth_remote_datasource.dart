import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../services/firebase_service.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final fa.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  AuthRemoteDataSource({
    required fa.FirebaseAuth auth,
    required FirebaseFirestore firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth,
        _firestore = firestore,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Stream<UserModel?> authStateChanges() {
    return _auth.authStateChanges().map(
          (user) => user == null ? null : UserModel.fromFirebase(user),
        );
  }

  UserModel? currentUser() {
    final user = _auth.currentUser;
    return user == null ? null : UserModel.fromFirebase(user);
  }

  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      await _ensureUserDoc(user);
      return UserModel.fromFirebase(user);
    } on fa.FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e), e);
    } catch (e) {
      throw AuthException('Sign in failed', e);
    }
  }

  Future<UserModel> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(displayName);
      await user.reload();
      final refreshed = _auth.currentUser!;
      await _ensureUserDoc(refreshed);
      return UserModel.fromFirebase(refreshed);
    } on fa.FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e), e);
    } catch (e) {
      throw AuthException('Registration failed', e);
    }
  }

  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google sign in was cancelled');
      }
      final googleAuth = await googleUser.authentication;
      final credential = fa.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user!;
      await _ensureUserDoc(user);
      return UserModel.fromFirebase(user);
    } on fa.FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e), e);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Google sign in failed', e);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on fa.FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e), e);
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut().catchError((_) => null);
    await _auth.signOut();
  }

  Future<void> updateProfile({String? displayName, String? photoUrl}) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Not signed in');
    if (displayName != null) await user.updateDisplayName(displayName);
    if (photoUrl != null) await user.updatePhotoURL(photoUrl);
    await user.reload();
    await _ensureUserDoc(_auth.currentUser!);
  }

  Future<void> _ensureUserDoc(fa.User user) async {
    final doc = _firestore.collection(FirestoreCollections.users).doc(user.uid);
    final snapshot = await doc.get();
    final model = UserModel.fromFirebase(user);
    if (!snapshot.exists) {
      await doc.set(model.toFirestore());
    } else {
      await doc.update({
        'displayName': model.displayName,
        'photoUrl': model.photoUrl,
        'email': model.email,
      });
    }
  }

  String _mapAuthError(fa.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found for that email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return e.message ?? 'Authentication failed';
    }
  }
}
