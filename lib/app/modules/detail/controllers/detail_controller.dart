import 'dart:async';

import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../../core/widgets/note_dialog.dart';
import '../../../data/models/episode_model.dart';
import '../../../data/models/show_model.dart';
import '../../../data/models/watchlist_item_model.dart';
import '../../../data/repository/show_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../routes/app_pages.dart';

class DetailController extends GetxController {
  DetailController(this._showRepository, this._watchlistRepository);

  final ShowRepository _showRepository;
  final WatchlistRepository _watchlistRepository;
  final _auth = AuthService.to;

  /// Serial yang dikirim dari Home via `Get.toNamed(..., arguments: show)`.
  late final ShowModel? show;

  final episodes = <EpisodeModel>[].obs;
  final isLoadingEpisodes = true.obs;
  final episodesError = ''.obs;

  final isSaved = false.obs;
  final isSaving = false.obs;

  StreamSubscription<bool>? _savedSubscription;
  Worker? _authWorker;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    show = args is ShowModel ? args : null;
    if (show == null) return;

    loadEpisodes();
    _listenSavedStatus();
    // Status tersimpan dipantau ulang saat user login/logout.
    _authWorker = ever(_auth.currentUser, (_) => _listenSavedStatus());
  }

  void _listenSavedStatus() {
    _savedSubscription?.cancel();
    if (!_auth.isLoggedIn || show == null) {
      isSaved.value = false;
      return;
    }
    _savedSubscription = _watchlistRepository
        .watchIsSaved(_auth.uid, show!.id)
        .listen((saved) => isSaved.value = saved, onError: (_) {});
  }

  Future<void> loadEpisodes() async {
    isLoadingEpisodes.value = true;
    episodesError.value = '';
    final result = await _showRepository.getEpisodes(show!.id);
    switch (result) {
      case Success(:final data):
        episodes.assignAll(data);
      case Failure(:final message):
        episodesError.value = message;
    }
    isLoadingEpisodes.value = false;
  }

  /// Aksi utama halaman Detail: simpan / hapus dari watchlist akun.
  Future<void> toggleWatchlist() async {
    if (isSaving.value || show == null) return;

    // AuthMiddleware untuk aksi: belum login → cegat ke /login dulu,
    // lalu kembali ke halaman ini setelah login berhasil.
    if (!_auth.isLoggedIn) {
      _auth.pendingRedirect = AuthService.redirectBack;
      await Get.toNamed(
        Routes.LOGIN,
        arguments: {'redirect': AuthService.redirectBack},
      );
      if (!_auth.isLoggedIn) return;
      // Beri waktu status tersimpan termuat sebelum lanjut.
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }

    if (isSaved.value) {
      await _remove();
    } else {
      await _save();
    }
  }

  Future<void> _save() async {
    final note = await NoteDialog.show(title: 'Simpan ke Watchlist');
    if (note == null) return;

    isSaving.value = true;
    final result = await _watchlistRepository.addToWatchlist(
      uid: _auth.uid,
      show: show!,
      note: note,
    );
    isSaving.value = false;

    switch (result) {
      case Success():
        AppSnackbar.success(
          'Tersimpan',
          '${show!.name} masuk ke Watchlist Saya.',
        );
      case Failure(:final message):
        AppSnackbar.error('Gagal Menyimpan', message);
    }
  }

  Future<void> _remove() async {
    isSaving.value = true;
    final result = await _watchlistRepository.remove(
      WatchlistItemModel.docId(_auth.uid, show!.id),
    );
    isSaving.value = false;

    switch (result) {
      case Success():
        AppSnackbar.success('Dihapus', '${show!.name} dihapus dari watchlist.');
      case Failure(:final message):
        AppSnackbar.error('Gagal Menghapus', message);
    }
  }

  void openWatchlist() => Get.toNamed(Routes.SAVED);

  @override
  void onClose() {
    _savedSubscription?.cancel();
    _authWorker?.dispose();
    super.onClose();
  }
}
