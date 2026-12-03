import 'package:dio/dio.dart';

import '../models/episode_model.dart';
import '../models/show_model.dart';

/// Sumber data jarak jauh: memanggil endpoint TVMaze via Dio.
abstract interface class ShowRemoteDataSource {
  Future<List<ShowModel>> fetchShows({int page = 0});
  Future<List<ShowModel>> searchShows(String query);
  Future<List<EpisodeModel>> fetchEpisodes(int showId);
}

class ShowRemoteDataSourceImpl implements ShowRemoteDataSource {
  ShowRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ShowModel>> fetchShows({int page = 0}) async {
    final response = await _dio.get<List<dynamic>>(
      '/shows',
      queryParameters: {'page': page},
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ShowModel.fromJson)
        .toList();
  }

  @override
  Future<List<ShowModel>> searchShows(String query) async {
    final response = await _dio.get<List<dynamic>>(
      '/search/shows',
      queryParameters: {'q': query},
    );
    // Respons pencarian berbentuk [{score, show: {...}}]
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((item) => item['show'])
        .whereType<Map<String, dynamic>>()
        .map(ShowModel.fromJson)
        .toList();
  }

  @override
  Future<List<EpisodeModel>> fetchEpisodes(int showId) async {
    final response = await _dio.get<List<dynamic>>('/shows/$showId/episodes');
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(EpisodeModel.fromJson)
        .toList();
  }
}
