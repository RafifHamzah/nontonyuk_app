import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/state_view.dart';
import '../controllers/saved_controller.dart';
import '../widgets/watchlist_tile.dart';

class SavedView extends GetView<SavedController> {
  const SavedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist Saya')),
      body: Column(
        children: [
          _AccountCard(controller: controller),
          Expanded(child: Obx(_buildList)),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage.value.isNotEmpty) {
      return StateView(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal Memuat',
        message: controller.errorMessage.value,
        actionLabel: 'Coba Lagi',
        onAction: controller.listen,
      );
    }
    if (controller.items.isEmpty) {
      return const StateView(
        icon: Icons.video_library_outlined,
        title: 'Watchlist Masih Kosong',
        message:
            'Buka detail serial di Home lalu tekan "Simpan ke Watchlist" untuk mencatatnya di sini.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: controller.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final item = controller.items[index];
        return WatchlistTile(
          item: item,
          onTap: () => controller.openDetail(item),
          onEdit: () => controller.editNote(item),
          onDelete: () => controller.delete(item),
        );
      },
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.controller});

  final SavedController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = controller.auth;
    final name = auth.displayName.isEmpty ? 'Pengguna' : auth.displayName;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white24,
            child: Text(
              name.characters.first.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  auth.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 2),
                Obx(
                  () => Text(
                    '${controller.items.length} serial tersimpan',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
            ),
            onPressed: controller.logout,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
