import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Kerangka grid berkilau (Shimmer) selama data serial dimuat.
class ShowGridShimmer extends StatelessWidget {
  const ShowGridShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF2A2638) : const Color(0xFFE6E2EE);
    final highlight = isDark
        ? const Color(0xFF3A3550)
        : const Color(0xFFF6F4FA);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        gridDelegate: homeGridDelegate,
        itemCount: 6,
        itemBuilder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(height: 12, width: 110, color: Colors.white),
            const SizedBox(height: 6),
            Container(height: 10, width: 70, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

const homeGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisSpacing: 16,
  crossAxisSpacing: 16,
  childAspectRatio: 0.58,
);
