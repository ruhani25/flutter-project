import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  DateTime? _lastResend;

  Stream<User?> authState() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<User?> register(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await cred.user?.sendEmailVerification();
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> resendVerification() async {
    final now = DateTime.now();
    if (_lastResend != null && now.difference(_lastResend!).inSeconds < 30) return;
    await _auth.currentUser?.sendEmailVerification();
    _lastResend = now;
  }

  Future<bool> refreshVerified() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> sendReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  Exception _map(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return Exception('Invalid email');
      case 'user-disabled':
        return Exception('User disabled');
      case 'user-not-found':
        return Exception('User not found');
      case 'wrong-password':
        return Exception('Wrong password');
      case 'email-already-in-use':
        return Exception('Email already in use');
      case 'weak-password':
        return Exception('Weak password');
      case 'operation-not-allowed':
        return Exception('Operation not allowed');
      case 'too-many-requests':
        return Exception('Too many requests');
      default:
        return Exception(e.message ?? e.code);
    }
  }
}
