import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/state_view.dart';
import '../controllers/home_controller.dart';
import '../widgets/show_card.dart';
import '../widgets/show_card_shimmer.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NontonYuk'),
        actions: [
          IconButton(
            tooltip: 'Watchlist Saya',
            onPressed: controller.openWatchlist,
            icon: const Icon(Icons.video_library_outlined),
          ),
          Obx(() {
            final auth = AuthService.to;
            if (!auth.isLoggedIn) {
              return IconButton(
                tooltip: 'Masuk',
                onPressed: controller.openLogin,
                icon: const Icon(Icons.login_rounded),
              );
            }
            final name = auth.displayName.isNotEmpty
                ? auth.displayName
                : auth.email;
            return Padding(
              padding: const EdgeInsets.only(right: 12, left: 4),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: controller.openWatchlist,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          _SearchField(controller: controller),
          Expanded(child: Obx(() => _buildContent())),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (controller.status.value) {
      case HomeStatus.loading:
        return const ShowGridShimmer();
      case HomeStatus.error:
        return StateView(
          icon: Icons.wifi_off_rounded,
          title: 'Gagal Memuat Data',
          message: controller.errorMessage.value,
          actionLabel: 'Coba Lagi',
          onAction: controller.loadShows,
        );
      case HomeStatus.empty:
        return StateView(
          icon: Icons.search_off_rounded,
          title: 'Serial Tidak Ditemukan',
          message: controller.isSearching
              ? 'Tidak ada hasil untuk "${controller.searchQuery.value.trim()}". Coba kata kunci lain.'
              : 'Belum ada serial untuk ditampilkan.',
        );
      case HomeStatus.success:
        final shows = controller.shows;
        return RefreshIndicator(
          onRefresh: controller.loadShows,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            gridDelegate: homeGridDelegate,
            itemCount: shows.length,
            itemBuilder: (_, index) => ShowCard(
              show: shows[index],
              onTap: () => controller.openDetail(shows[index]),
            ),
          ),
        );
    }
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Obx(
        () => TextField(
          controller: controller.searchController,
          onChanged: controller.onSearchChanged,
          onSubmitted: controller.onSearchSubmitted,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari judul serial, mis. "The Office"',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: controller.searchQuery.value.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: controller.clearSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
      ),
    );
  }
}
