import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Klien HTTP tunggal untuk TVMaze Public API (tanpa API Key).
class DioClient {
  static const baseUrl = 'https://api.tvmaze.com';

  DioClient()
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Accept': 'application/json'},
        ),
      ) {
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          logPrint: (message) => debugPrint('[Dio] $message'),
        ),
      );
    }
  }

  final Dio dio;
}
