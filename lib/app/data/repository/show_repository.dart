import 'package:dio/dio.dart';

import '../../core/network/dio_exception.dart';
import '../../core/network/result.dart';
import '../models/episode_model.dart';
import '../models/show_model.dart';
import '../remote/show_remote_datasource.dart';

/// Repository serial TV: satu-satunya pintu Controller untuk data TVMaze.
abstract interface class ShowRepository {
  Future<Result<List<ShowModel>>> getPopularShows();
  Future<Result<List<ShowModel>>> searchShows(String query);
  Future<Result<List<EpisodeModel>>> getEpisodes(int showId);
}

class ShowRepositoryImpl implements ShowRepository {
  ShowRepositoryImpl(this._remote);

  final ShowRemoteDataSource _remote;

  @override
  Future<Result<List<ShowModel>>> getPopularShows() {
    return _guard(() async {
      final shows = await _remote.fetchShows();
      // Urutkan berdasarkan tingkat popularitas (weight) TVMaze.
      shows.sort((a, b) => b.weight.compareTo(a.weight));
      return shows;
    });
  }

  @override
  Future<Result<List<ShowModel>>> searchShows(String query) {
    return _guard(() => _remote.searchShows(query));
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
