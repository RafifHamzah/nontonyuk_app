import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Poster serial dengan placeholder & fallback jika gambar kosong/gagal.
class ShowPoster extends StatelessWidget {
  const ShowPoster({
    super.key,
    required this.url,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholderColor = Theme.of(
      context,
    ).colorScheme.primary.withValues(alpha: 0.08);
    final fallback = Container(
      color: placeholderColor,
      alignment: Alignment.center,
      child: Icon(
        Icons.movie_filter_outlined,
        size: 40,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: url.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              placeholder: (_, _) => Container(color: placeholderColor),
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}
