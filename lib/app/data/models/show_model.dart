import 'package:hive_ce/hive.dart';

import '../../core/utils/text_utils.dart';

part 'show_model.g.dart';

/// Model serial TV dari TVMaze (`/shows`, `/search/shows`, `/shows/{id}`).
///
/// Semua field opsional dari API ditangani null-safe dengan fallback,
/// karena tidak semua serial punya gambar, rating, network, atau sinopsis.
///
/// Bonus B: dianotasi `@HiveType` agar daftar Home bisa di-cache offline
/// memakai Hive CE (TypeAdapter dibuat oleh build_runner → `show_model.g.dart`).
@HiveType(typeId: 0)
class ShowModel {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final List<String> genres;
  @HiveField(3)
  final String status;
  @HiveField(4)
  final String language;
  @HiveField(5)
  final String premiered;
  @HiveField(6)
  final double? rating;
  @HiveField(7)
  final int? runtime;
  @HiveField(8)
  final String imageMedium;
  @HiveField(9)
  final String imageOriginal;
  @HiveField(10)
  final String summary;
  @HiveField(11)
  final String network;
  @HiveField(12)
  final String scheduleTime;
  @HiveField(13)
  final List<String> scheduleDays;
  @HiveField(14)
  final String officialSite;
  @HiveField(15)
  final int weight;

  const ShowModel({
    required this.id,
    required this.name,
    this.genres = const [],
    this.status = '',
    this.language = '',
    this.premiered = '',
    this.rating,
    this.runtime,
    this.imageMedium = '',
    this.imageOriginal = '',
    this.summary = '',
    this.network = '',
    this.scheduleTime = '',
    this.scheduleDays = const [],
    this.officialSite = '',
    this.weight = 0,
  });

  factory ShowModel.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as Map<String, dynamic>?;
    final rating = json['rating'] as Map<String, dynamic>?;
    final schedule = json['schedule'] as Map<String, dynamic>?;
    final network = json['network'] as Map<String, dynamic>?;
    final webChannel = json['webChannel'] as Map<String, dynamic>?;

    return ShowModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Tanpa Judul',
      genres: (json['genres'] as List?)?.whereType<String>().toList() ?? [],
      status: json['status'] as String? ?? '',
      language: json['language'] as String? ?? '',
      premiered: json['premiered'] as String? ?? '',
      rating: (rating?['average'] as num?)?.toDouble(),
      runtime:
          (json['runtime'] as num?)?.toInt() ??
          (json['averageRuntime'] as num?)?.toInt(),
      imageMedium: image?['medium'] as String? ?? '',
      imageOriginal:
          image?['original'] as String? ?? image?['medium'] as String? ?? '',
      summary: TextUtils.stripHtml(json['summary'] as String?),
      network:
          network?['name'] as String? ?? webChannel?['name'] as String? ?? '',
      scheduleTime: schedule?['time'] as String? ?? '',
      scheduleDays:
          (schedule?['days'] as List?)?.whereType<String>().toList() ?? [],
      officialSite: json['officialSite'] as String? ?? '',
      weight: (json['weight'] as num?)?.toInt() ?? 0,
    );
  }

  /// Tahun tayang perdana, mis. "2013" (kosong jika tidak diketahui).
  String get year => premiered.length >= 4 ? premiered.substring(0, 4) : '';

  String get ratingLabel => rating == null ? '-' : rating!.toStringAsFixed(1);

  String get genreLabel => genres.isEmpty ? 'Umum' : genres.take(2).join(', ');

  bool get hasImage => imageMedium.isNotEmpty;

  /// Jadwal tayang dalam bahasa Indonesia, mis. "Kamis, 22:00".
  String get scheduleLabel {
    final days = scheduleDays.map(TextUtils.translateDay).join(', ');
    if (days.isEmpty && scheduleTime.isEmpty) return 'Jadwal belum tersedia';
    if (scheduleTime.isEmpty) return days;
    if (days.isEmpty) return 'Pukul $scheduleTime';
    return '$days, $scheduleTime';
  }
}
