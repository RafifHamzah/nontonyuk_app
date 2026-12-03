import 'package:dio/dio.dart';

import '../../core/network/dio_exception.dart';
import '../../core/network/result.dart';
import '../local/show_local_datasource.dart';
import '../models/episode_model.dart';
import '../models/show_feed.dart';
import '../remote/show_remote_datasource.dart';

/// Repository serial TV: satu-satunya pintu Controller untuk data TVMaze.
/// Mengutamakan data API, lalu jatuh ke cache Hive saat offline (Bonus B).
abstract interface class ShowRepository {
  Future<Result<ShowFeed>> getPopularShows();
  Future<Result<ShowFeed>> searchShows(String query);
  Future<Result<List<EpisodeModel>>> getEpisodes(int showId);
}

class ShowRepositoryImpl implements ShowRepository {
  ShowRepositoryImpl(this._remote, [this._local]);

  final ShowRemoteDataSource _remote;
  final ShowLocalDataSource? _local;

  @override
  Future<Result<ShowFeed>> getPopularShows() async {
    final result = await _guard(() async {
      final shows = await _remote.fetchShows();
      // Urutkan berdasarkan tingkat popularitas (weight) TVMaze.
      shows.sort((a, b) => b.weight.compareTo(a.weight));
      return shows;
    });

    switch (result) {
      case Success(:final data):
        await _local?.cacheShows(data);
        return Success(ShowFeed(data));
      case Failure(:final message):
        final cached = _local?.getCachedShows() ?? const [];
        if (cached.isEmpty) return Failure(message);
        return Success(ShowFeed(cached, fromCache: true));
    }
  }

  @override
  Future<Result<ShowFeed>> searchShows(String query) async {
    final result = await _guard(() => _remote.searchShows(query));
    switch (result) {
      case Success(:final data):
        return Success(ShowFeed(data));
      case Failure(:final message):
        // Offline: cari judul di cache lokal agar pencarian tetap berfungsi.
        final cached = _local?.getCachedShows() ?? const [];
        if (cached.isEmpty) return Failure(message);
        final keyword = query.toLowerCase();
        final matches = cached
            .where((show) => show.name.toLowerCase().contains(keyword))
            .toList();
        return Success(ShowFeed(matches, fromCache: true));
    }
  }

  @override
  Future<Result<List<EpisodeModel>>> getEpisodes(int showId) {
    return _guard(() => _remote.fetchEpisodes(showId));
  }

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on DioException catch (e) {
      return Failure(ErrorHandler.fromDioException(e).message);
    } catch (_) {
      return const Failure('Terjadi kesalahan saat memuat data.');
    }
  }
}
