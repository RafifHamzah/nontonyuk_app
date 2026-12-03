import 'package:dio/dio.dart';

/// Kegagalan jaringan dengan pesan ramah berbahasa Indonesia.
class NetworkFailure implements Exception {
  final String message;

  const NetworkFailure(this.message);

  @override
  String toString() => message;
}

/// Menerjemahkan [DioException] menjadi [NetworkFailure].
class ErrorHandler {
  const ErrorHandler._();

  static NetworkFailure fromDioException(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const NetworkFailure(
        'Waktu koneksi habis. Periksa jaringan lalu coba lagi.',
      ),
      DioExceptionType.connectionError => const NetworkFailure(
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
      ),
      DioExceptionType.badResponse => _fromStatusCode(
        exception.response?.statusCode,
      ),
      DioExceptionType.cancel => const NetworkFailure(
        'Permintaan dibatalkan.',
      ),
      _ => const NetworkFailure(
        'Tidak dapat terhubung ke server. Coba lagi nanti.',
      ),
    };
  }

  static NetworkFailure _fromStatusCode(int? code) {
    return switch (code) {
      404 => const NetworkFailure('Data tidak ditemukan.'),
      429 => const NetworkFailure(
        'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
      ),
      _ => NetworkFailure(
        'Server gagal memproses permintaan${code == null ? '.' : ' ($code).'}',
      ),
    };
  }
}
