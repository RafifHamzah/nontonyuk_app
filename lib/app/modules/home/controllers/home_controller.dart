import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/models/show_model.dart';
import '../../../data/repository/show_repository.dart';
import '../../../routes/app_pages.dart';

enum HomeStatus { loading, success, empty, error }

class HomeController extends GetxController {
  HomeController(this._repository);

  static const allGenres = 'Semua';

  final ShowRepository _repository;

  final searchController = TextEditingController();

  final status = HomeStatus.loading.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;

  /// Data mentah dari repository (API atau cache offline).
  final _shows = <ShowModel>[].obs;

  /// Bonus A: genre yang dipilih & daftar genre yang tersedia di data saat ini.
  final selectedGenre = allGenres.obs;
  final genres = <String>[allGenres].obs;

  /// Bonus B: true jika data berasal dari cache Hive (offline).
  final isOffline = false.obs;

  Worker? _searchWorker;
  int _requestId = 0;

  bool get isSearching => searchQuery.value.trim().isNotEmpty;

  /// Daftar yang ditampilkan = hasil API/pencarian ∩ filter genre.
  List<ShowModel> get visibleShows {
    final genre = selectedGenre.value;
    if (genre == allGenres) return _shows;
    return _shows.where((show) => show.genres.contains(genre)).toList();
  }

  @override
  void onInit() {
    super.onInit();
    // Debounce: API pencarian baru dipanggil 500 ms setelah user berhenti mengetik.
    _searchWorker = debounce<String>(
      searchQuery,
      (_) => loadShows(),
      time: const Duration(milliseconds: 500),
    );
    loadShows();
  }

  void onSearchChanged(String value) => searchQuery.value = value;

  void onSearchSubmitted(String value) {
    searchQuery.value = value;
    loadShows();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    loadShows();
  }

  void selectGenre(String genre) {
    selectedGenre.value = genre;
    _updateStatus();
  }

  Future<void> loadShows() async {
    final requestId = ++_requestId;
    final query = searchQuery.value.trim();
    status.value = HomeStatus.loading;

    final result = query.isEmpty
        ? await _repository.getPopularShows()
        : await _repository.searchShows(query);

    // Abaikan respons lama jika user sudah mengetik kata kunci baru.
    if (requestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        _shows.assignAll(data.shows);
        isOffline.value = data.fromCache;
        _rebuildGenres();
        _updateStatus();
      case Failure(:final message):
        errorMessage.value = message;
        status.value = HomeStatus.error;
    }
  }

  /// Genre disusun dinamis dari data API, diurutkan dari yang terbanyak.
  void _rebuildGenres() {
    final counts = <String, int>{};
    for (final show in _shows) {
      for (final genre in show.genres) {
        counts[genre] = (counts[genre] ?? 0) + 1;
      }
    }
    final sorted = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    genres.assignAll([allGenres, ...sorted]);
    if (!genres.contains(selectedGenre.value)) {
      selectedGenre.value = allGenres;
    }
  }

  void _updateStatus() {
    status.value = visibleShows.isEmpty ? HomeStatus.empty : HomeStatus.success;
  }

  /// Kirim objek serial ke halaman Detail lewat arguments GetX.
  void openDetail(ShowModel show) =>
      Get.toNamed(Routes.DETAIL, arguments: show);

  /// Dijaga AuthMiddleware: belum login → diarahkan ke /login dulu.
  void openWatchlist() => Get.toNamed(Routes.SAVED);

  void openLogin() {
    AuthService.to.pendingRedirect = AuthService.redirectBack;
    Get.toNamed(
      Routes.LOGIN,
      arguments: {'redirect': AuthService.redirectBack},
    );
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }
}
