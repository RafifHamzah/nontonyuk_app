import 'package:firebase_core/firebase_core.dart';

import '../../core/network/result.dart';
import '../models/show_model.dart';
import '../models/watchlist_item_model.dart';
import '../remote/watchlist_remote_datasource.dart';

/// Repository watchlist pribadi (Create, Read real-time, Update catatan, Delete).
abstract interface class WatchlistRepository {
  Stream<List<WatchlistItemModel>> watchWatchlist(String uid);
  Stream<bool> watchIsSaved(String uid, int showId);
  Future<Result<void>> addToWatchlist({
    required String uid,
    required ShowModel show,
    required String note,
  });
  Future<Result<void>> updateNote(String docId, String note);
  Future<Result<void>> remove(String docId);
}

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._remote);

  final WatchlistRemoteDataSource _remote;

  @override
  Stream<List<WatchlistItemModel>> watchWatchlist(String uid) =>
      _remote.watchByUser(uid);

  @override
  Stream<bool> watchIsSaved(String uid, int showId) =>
      _remote.watchIsSaved(uid, showId);

  @override
  Future<Result<void>> addToWatchlist({
    required String uid,
    required ShowModel show,
    required String note,
  }) {
    return _guard(
      () => _remote.save(
        WatchlistItemModel.fromShow(uid: uid, show: show, note: note),
      ),
    );
  }

  @override
  Future<Result<void>> updateNote(String docId, String note) =>
      _guard(() => _remote.updateNote(docId, note));

  @override
  Future<Result<void>> remove(String docId) =>
      _guard(() => _remote.delete(docId));

  Future<Result<void>> _guard(Future<void> Function() call) async {
    try {
      await call();
      return const Success(null);
    } on FirebaseException catch (e) {
      return Failure(mapFirestoreError(e));
    } catch (_) {
      return const Failure('Terjadi kesalahan. Coba lagi.');
    }
  }

  static String mapFirestoreError(FirebaseException e) {
    return switch (e.code) {
      'permission-denied' => 'Akses ditolak. Pastikan Anda sudah login.',
      'unavailable' => 'Server tidak dapat dijangkau. Periksa internet Anda.',
      'not-found' => 'Data tidak ditemukan.',
      _ => e.message ?? 'Gagal memproses data watchlist.',
    };
  }
}
