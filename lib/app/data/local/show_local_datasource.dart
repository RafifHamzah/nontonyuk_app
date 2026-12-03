import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../../hive_registrar.g.dart';
import '../models/show_model.dart';

/// Bonus B — Cache lokal daftar Home memakai Hive CE + TypeAdapter.
/// Saat HP offline (mode pesawat), daftar serial terakhir tetap bisa tampil.
abstract interface class ShowLocalDataSource {
  List<ShowModel> getCachedShows();
  DateTime? get lastUpdated;
  Future<void> cacheShows(List<ShowModel> shows);
}

class ShowLocalDataSourceImpl implements ShowLocalDataSource {
  static const _boxName = 'shows_cache_box';
  static const _showsKey = 'popular_shows';
  static const _updatedKey = 'updated_at';

  late final Box<dynamic> _box;

  /// Dipanggil sekali di `main()` sebelum `runApp`.
  static Future<ShowLocalDataSourceImpl> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapters();
    }
    final source = ShowLocalDataSourceImpl();
    source._box = await Hive.openBox<dynamic>(_boxName);
    return source;
  }

  @override
  List<ShowModel> getCachedShows() {
    final cached = _box.get(_showsKey);
    if (cached is! List) return const [];
    return cached.whereType<ShowModel>().toList();
  }

  @override
  DateTime? get lastUpdated {
    final millis = _box.get(_updatedKey);
    return millis is int ? DateTime.fromMillisecondsSinceEpoch(millis) : null;
  }

  @override
  Future<void> cacheShows(List<ShowModel> shows) async {
    await _box.put(_showsKey, shows);
    await _box.put(_updatedKey, DateTime.now().millisecondsSinceEpoch);
  }
}
