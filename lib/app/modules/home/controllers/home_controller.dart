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

  final ShowRepository _repository;

  final searchController = TextEditingController();

  final status = HomeStatus.loading.obs;
  final shows = <ShowModel>[].obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;

  Worker? _searchWorker;
  int _requestId = 0;

  bool get isSearching => searchQuery.value.trim().isNotEmpty;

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
        shows.assignAll(data);
        status.value = data.isEmpty ? HomeStatus.empty : HomeStatus.success;
      case Failure(:final message):
        errorMessage.value = message;
        status.value = HomeStatus.error;
    }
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
