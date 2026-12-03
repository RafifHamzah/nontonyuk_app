import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../core/utils/validators.dart';

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isPasswordHidden = true.obs;
  final isConfirmHidden = true.obs;
  final isLoading = false.obs;

  final _auth = AuthService.to;

  String? validateName(String? value) => Validators.name(value);
  String? validateEmail(String? value) => Validators.email(value);
  String? validatePassword(String? value) => Validators.password(value);
  String? validateConfirm(String? value) =>
      Validators.confirmPassword(value, passwordController.text);

  Future<void> register() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await _auth.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      AppSnackbar.success(
        'Pendaftaran Berhasil',
        'Akun ${emailController.text.trim()} berhasil dibuat.',
      );
      await _auth.completeAuthFlow();
    } on FirebaseAuthException catch (e) {
      AppSnackbar.error('Pendaftaran Gagal', _auth.mapError(e));
    } catch (_) {
      AppSnackbar.error('Pendaftaran Gagal', 'Terjadi kesalahan. Coba lagi.');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
