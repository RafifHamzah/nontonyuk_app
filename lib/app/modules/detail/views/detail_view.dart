import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/text_utils.dart';
import '../../../core/widgets/show_poster.dart';
import '../../../core/widgets/state_view.dart';
import '../../../data/models/show_model.dart';
import '../controllers/detail_controller.dart';
import '../widgets/info_chip.dart';

class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final show = controller.show;
    if (show == null) {
      return Scaffold(
        appBar: AppBar(),
        body: StateView(
          icon: Icons.error_outline_rounded,
          title: 'Data Tidak Ditemukan',
          message: 'Silakan kembali dan pilih serial dari halaman Home.',
          actionLabel: 'Kembali',
          onAction: Get.back,
        ),
      );
    }

    final theme = Theme.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            stretch: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            leading: _CircleIconButton(
              tooltip: 'Kembali',
              icon: Icons.arrow_back_rounded,
              onPressed: Get.back,
            ),
            actions: [
              _CircleIconButton(
                tooltip: 'Watchlist Saya',
                icon: Icons.video_library_outlined,
                onPressed: controller.openWatchlist,
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'poster-${show.id}',
                    child: ShowPoster(url: show.imageOriginal, borderRadius: 0),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.5, 1],
                        colors: [
                          Colors.transparent,
                          theme.scaffoldBackgroundColor,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList.list(
              children: [
                Text(
                  show.year.isEmpty ? show.name : '${show.name} (${show.year})',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    InfoChip(
                      icon: Icons.star_rounded,
                      label: show.ratingLabel,
                      color: AppColors.accent,
                    ),
                    if (show.status.isNotEmpty)
                      InfoChip(
                        icon: Icons.circle,
                        label: TextUtils.translateStatus(show.status),
                        color: show.status == 'Running'
                            ? AppColors.success
                            : theme.hintColor,
                      ),
                    if (show.language.isNotEmpty)
                      InfoChip(
                        icon: Icons.language_rounded,
                        label: show.language,
                      ),
                    if (show.runtime != null)
                      InfoChip(
                        icon: Icons.timer_outlined,
                        label: '${show.runtime} menit',
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (show.genres.isNotEmpty)
                  _InfoRow(
                    icon: Icons.category_outlined,
                    label: 'Genre',
                    value: show.genres.join(', '),
                  ),
                _InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Jadwal',
                  value: show.scheduleLabel,
                ),
                if (show.network.isNotEmpty)
                  _InfoRow(
                    icon: Icons.tv_rounded,
                    label: 'Network',
                    value: show.network,
                  ),
                const SizedBox(height: 16),
                Text(
                  'Sinopsis',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  show.summary.isEmpty
                      ? 'Sinopsis belum tersedia untuk serial ini.'
                      : show.summary,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
                const SizedBox(height: 24),
                _EpisodeSection(controller: controller, show: show),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Obx(() {
          final saved = controller.isSaved.value;
          final saving = controller.isSaving.value;
          final icon = saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Icon(
                  saved
                      ? Icons.bookmark_remove_rounded
                      : Icons.bookmark_add_rounded,
                );
          final label = Text(
            saved ? 'Hapus dari Watchlist' : 'Simpan ke Watchlist',
          );
          final onPressed = saving ? null : controller.toggleWatchlist;
          return saved
              ? OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  onPressed: onPressed,
                  icon: icon,
                  label: label,
                )
              : ElevatedButton.icon(
                  onPressed: onPressed,
                  icon: icon,
                  label: label,
                );
        }),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          SizedBox(
            width: 72,
            child: Text(label, style: TextStyle(color: theme.hintColor)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeSection extends StatelessWidget {
  const _EpisodeSection({required this.controller, required this.show});

  final DetailController controller;
  final ShowModel show;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      final episodes = controller.episodes;
      Widget body;
      if (controller.isLoadingEpisodes.value) {
        body = const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      } else if (controller.episodesError.value.isNotEmpty) {
        body = Row(
          children: [
            Expanded(
              child: Text(
                controller.episodesError.value,
                style: TextStyle(color: theme.hintColor),
              ),
            ),
            TextButton(
              onPressed: controller.loadEpisodes,
              child: const Text('Coba Lagi'),
            ),
          ],
        );
      } else if (episodes.isEmpty) {
        body = Text(
          'Belum ada data episode.',
          style: TextStyle(color: theme.hintColor),
        );
      } else {
        final latest = episodes.reversed.take(5).toList();
        body = Column(
          children: [
            for (final episode in latest)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary.withValues(
                    alpha: 0.12,
                  ),
                  child: Text(
                    episode.number?.toString() ?? 'SP',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(
                  episode.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    episode.code,
                    if (episode.airdate.isNotEmpty) episode.airdate,
                  ].join(' • '),
                ),
              ),
          ],
        );
      }

      final seasons = episodes.map((e) => e.season).toSet().length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            episodes.isEmpty
                ? 'Episode Terbaru'
                : 'Episode Terbaru ($seasons musim • ${episodes.length} episode)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          body,
        ],
      );
    });
  }
}

/// Tombol ikon berlatar gelap transparan agar tetap terbaca di atas poster.
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.45),
          foregroundColor: Colors.white,
        ),
        icon: Icon(icon),
      ),
    );
  }
}
