import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AuthServiceException('We could not create your account.');
    }

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': user.email ?? email.trim(),
        'photoUrl': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
        'statusNote': '',
      });
    } on FirebaseException {
      try {
        await user.delete();
      } on FirebaseException {
        try {
          await _auth.signOut();
        } on FirebaseException {
          throw const AuthServiceException(
            'Your account was created, but we could not save its profile. '
            'Please try signing in again.',
          );
        }
        throw const AuthServiceException(
          'Your account was created, but we could not save its profile. '
          'Please try signing in again.',
        );
      }
      rethrow;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;
}
