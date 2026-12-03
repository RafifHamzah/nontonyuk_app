import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';

import '../controllers/home_controller.dart';

/// Bonus A — Chip filter genre yang disusun dinamis dari data API.
class GenreFilterBar extends StatelessWidget {
  const GenreFilterBar({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Obx(() {
        final genres = controller.genres;
        final selected = controller.selectedGenre.value;
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: genres.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, index) {
            final genre = genres[index];
            final isSelected = genre == selected;
            return ChoiceChip(
              label: Text(genre, softWrap: false),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : null,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
              side: isSelected ? BorderSide.none : null,
              onSelected: (_) => controller.selectGenre(genre),
            );
          },
        );
      }),
    );
  }
}
