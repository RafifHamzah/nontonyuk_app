import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../core/utils/validators.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;

  final _auth = AuthService.to;

  /// True jika halaman ini dibuka karena dicegat (ada halaman di belakangnya).
  bool get isRedirected => _auth.pendingRedirect != null;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['redirect'] is String) {
      _auth.pendingRedirect = args['redirect'] as String;
    }
  }

  String? validateEmail(String? value) => Validators.email(value);
  String? validatePassword(String? value) => Validators.password(value);

  void togglePasswordVisibility() => isPasswordHidden.toggle();

  Future<void> login() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await _auth.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      AppSnackbar.success(
        'Berhasil Masuk',
        'Selamat datang kembali, ${_auth.displayName.isEmpty ? _auth.email : _auth.displayName}!',
      );
      await _auth.completeAuthFlow();
    } on FirebaseAuthException catch (e) {
      AppSnackbar.error('Login Gagal', _auth.mapError(e));
    } catch (_) {
      AppSnackbar.error('Login Gagal', 'Terjadi kesalahan. Coba lagi.');
    } finally {
      isLoading.value = false;
    }
  }

  void goToRegister() => Get.toNamed(Routes.REGISTER);

  /// Masuk ke katalog tanpa login (fitur akun tetap dijaga AuthMiddleware).
  void skipToCatalog() {
    _auth.pendingRedirect = null;
    Get.offAllNamed(Routes.HOME);
  }

  void cancelRedirect() {
    _auth.pendingRedirect = null;
    Get.back();
  }

  @override
  void onClose() {
    // Halaman ditutup tanpa login (mis. tombol back) → buang redirect lama.
    if (!_auth.isLoggedIn) _auth.pendingRedirect = null;
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
