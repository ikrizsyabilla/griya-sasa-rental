import 'package:firebase_auth/firebase_auth.dart';

/// Membungkus FirebaseAuth supaya layar tidak memanggil Firebase langsung.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream status login: User? (null = belum login).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Stream yang juga menyala saat profil berubah (misalnya nama diperbarui).
  Stream<User?> get userChanges => _auth.userChanges();

  User? get currentUser => _auth.currentUser;
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user?.updateDisplayName(name.trim());
  }

  Future<void> signOut() => _auth.signOut();

  /// Mengubah kode error Firebase menjadi pesan Bahasa Indonesia.
  static String messageFromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return 'Terjadi kesalahan ($code).';
    }
  }
}
