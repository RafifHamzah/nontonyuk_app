import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../core/widgets/note_dialog.dart';
import '../../../data/models/watchlist_item_model.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../routes/app_pages.dart';

/// Halaman "Watchlist Saya": catatan akun dari Cloud Firestore (real-time).
class SavedController extends GetxController {
  SavedController(this._repository);

  final WatchlistRepository _repository;
  final auth = AuthService.to;

  final items = <WatchlistItemModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  StreamSubscription<List<WatchlistItemModel>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    listen();
  }

  /// Read real-time: daftar otomatis diperbarui setiap ada perubahan data.
  void listen() {
    _subscription?.cancel();
    isLoading.value = true;
    errorMessage.value = '';
    _subscription = _repository
        .watchWatchlist(auth.uid)
        .listen(
          (data) {
            items.assignAll(data);
            isLoading.value = false;
          },
          onError: (Object error) {
            errorMessage.value =
                'Gagal memuat watchlist. Periksa koneksi lalu coba lagi.';
            isLoading.value = false;
          },
        );
  }

  void openDetail(WatchlistItemModel item) =>
      Get.toNamed(Routes.DETAIL, arguments: item.toShow());

  Future<void> editNote(WatchlistItemModel item) async {
    final note = await NoteDialog.show(
      title: 'Ubah Catatan',
      initialNote: item.note,
    );
    if (note == null || note == item.note) return;

    final result = await _repository.updateNote(item.id, note);
    switch (result) {
      case Success():
        AppSnackbar.success('Catatan Diperbarui', item.name);
      case Failure(:final message):
        AppSnackbar.error('Gagal Memperbarui', message);
    }
  }

  Future<void> delete(WatchlistItemModel item) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus dari Watchlist?'),
        content: Text('"${item.name}" beserta catatannya akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await _repository.remove(item.id);
    switch (result) {
      case Success():
        AppSnackbar.success('Dihapus', '${item.name} dihapus dari watchlist.');
      case Failure(:final message):
        AppSnackbar.error('Gagal Menghapus', message);
    }
  }

  Future<void> logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: Text('Anda akan keluar dari ${auth.email}.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _subscription?.cancel();
    _subscription = null;
    await auth.logout();
    AppSnackbar.success('Berhasil Logout', 'Sampai jumpa lagi!');
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
