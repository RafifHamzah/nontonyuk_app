import '../../core/utils/text_utils.dart';

/// Model episode dari endpoint `/shows/{id}/episodes`.
class EpisodeModel {
  final int id;
  final String name;
  final int season;
  final int? number;
  final String airdate;
  final double? rating;
  final String summary;

  const EpisodeModel({
    required this.id,
    required this.name,
    required this.season,
    this.number,
    this.airdate = '',
    this.rating,
    this.summary = '',
  });

  factory EpisodeModel.fromJson(Map<String, dynamic> json) {
    final rating = json['rating'] as Map<String, dynamic>?;
    return EpisodeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Episode',
      season: (json['season'] as num?)?.toInt() ?? 0,
      number: (json['number'] as num?)?.toInt(),
      airdate: json['airdate'] as String? ?? '',
      rating: (rating?['average'] as num?)?.toDouble(),
      summary: TextUtils.stripHtml(json['summary'] as String?),
    );
  }

  /// Kode episode, mis. "S01E05" (atau "S01 Spesial" jika tanpa nomor).
  String get code {
    final s = 'S${season.toString().padLeft(2, '0')}';
    return number == null
        ? '$s Spesial'
        : '${s}E${number.toString().padLeft(2, '0')}';
  }
}
