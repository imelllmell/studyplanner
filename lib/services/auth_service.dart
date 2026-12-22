import 'package:firebase_auth/firebase_auth.dart' as fb;

class AuthUser {
  final String uid;
  final String? email;
  final String? displayName;

  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
  });
}

class AuthService {
  AuthService({fb.FirebaseAuth? auth})
      : _auth = auth ?? fb.FirebaseAuth.instance;
  final fb.FirebaseAuth _auth;

  static AuthUser? _toAuthUser(fb.User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  Stream<AuthUser?> get authChanges =>
      _auth.authStateChanges().map(_toAuthUser);

  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  Future<AuthUser> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _toAuthUser(cred.user)!;
  }

  Future<AuthUser> register(String nama, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user!.updateDisplayName(nama.trim());
    await cred.user!.reload();
    return _toAuthUser(_auth.currentUser)!;
  }

  Future<void> logout() => _auth.signOut();

  Future<void> kirimResetKataSandi(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  static String pesanError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'operation-not-allowed':
        return 'Login email belum diaktifkan di Firebase Console.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti.';
      default:
        return e.message ?? 'Autentikasi gagal.';
    }
  }
}