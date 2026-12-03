import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/network/result.dart';
import '../../../data/models/show_model.dart';
import '../../../data/repository/show_repository.dart';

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

  void openDetail(ShowModel show) {
    // Navigasi ke Detail ditambahkan di branch feat/detail-firestore.
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }
}
