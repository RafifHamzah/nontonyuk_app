import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/theme_service.dart';

/// Tombol ikon Matahari/Bulan untuk mengganti tema terang/gelap.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final service = ThemeService.to;
    return Obx(
      () => IconButton(
        tooltip: service.isDarkMode.value ? 'Mode Terang' : 'Mode Gelap',
        onPressed: service.toggleTheme,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) =>
              RotationTransition(turns: animation, child: child),
          child: Icon(
            service.isDarkMode.value
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            key: ValueKey(service.isDarkMode.value),
          ),
        ),
      ),
    );
  }
}
