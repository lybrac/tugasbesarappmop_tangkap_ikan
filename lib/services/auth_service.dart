import 'package:firebase_auth/firebase_auth.dart';

import '../utils/auth_messages.dart';

/// Error login/daftar yang pesannya sudah dalam bahasa Indonesia.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Pembungkus Firebase Authentication email/password (syarat W7).
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Didengar AuthGate: null berarti belum login.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) =>
      _run(() => _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password));

  Future<void> register(String email, String password) =>
      _run(() => _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password));

  Future<void> signOut() => _auth.signOut();

  Future<void> _run(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(authMessage(e.code));
    }
  }
}
