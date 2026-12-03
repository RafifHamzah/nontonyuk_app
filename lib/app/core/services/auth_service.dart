import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';

/// Layanan autentikasi global berbasis Firebase Authentication.
class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  /// Penanda redirect khusus: kembali ke halaman sebelumnya (mis. Detail)
  /// setelah login, dipakai saat aksi "Simpan" dicegat.
  static const redirectBack = 'back';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _subscription;

  final currentUser = Rxn<User>();

  /// Rute tujuan yang dicegat AuthMiddleware sebelum pengguna login.
  String? pendingRedirect;

  bool get isLoggedIn => currentUser.value != null;
  String get uid => currentUser.value?.uid ?? '';
  String get email => currentUser.value?.email ?? '';
  String get displayName => currentUser.value?.displayName ?? '';

  AuthService init() {
    currentUser.value = _auth.currentUser;
    _subscription = _auth.authStateChanges().listen(
      (user) => currentUser.value = user,
    );
    return this;
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(name);
    await credential.user?.reload();
    currentUser.value = _auth.currentUser;
  }

  Future<void> login({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    currentUser.value = credential.user;
  }

  Future<void> logout() async {
    await _auth.signOut();
    currentUser.value = null;
    pendingRedirect = null;
    await Get.offAllNamed(Routes.LOGIN);
  }

  /// Navigasi setelah login/register berhasil:
  /// - `back`     → tutup halaman Login/Register, kembali ke halaman asal.
  /// - rute lain  → buka rute yang tadi dicegat AuthMiddleware.
  /// - tidak ada  → masuk ke Home.
  Future<void> completeAuthFlow() async {
    final redirect = pendingRedirect;
    pendingRedirect = null;

    if (redirect == null) {
      await Get.offAllNamed(Routes.HOME);
      return;
    }

    Get.until(
      (route) =>
          route.settings.name != Routes.LOGIN &&
          route.settings.name != Routes.REGISTER,
    );
    if (redirect != redirectBack) {
      await Get.toNamed(redirect);
    }
  }

  String mapError(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' => 'Email ini sudah terdaftar. Silakan masuk.',
      'invalid-email' => 'Format email tidak valid.',
      'weak-password' => 'Kata sandi terlalu lemah (minimal 6 karakter).',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Email atau kata sandi salah.',
      'user-disabled' => 'Akun ini telah dinonaktifkan.',
      'too-many-requests' =>
        'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
      'network-request-failed' => 'Tidak ada koneksi internet.',
      'operation-not-allowed' =>
        'Metode login Email/Password belum diaktifkan di Firebase Console.',
      _ => error.message ?? 'Terjadi kesalahan autentikasi.',
    };
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
