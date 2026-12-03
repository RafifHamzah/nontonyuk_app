import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/watchlist_item_model.dart';

/// Akses langsung ke koleksi `watchlist` di Cloud Firestore.
abstract interface class WatchlistRemoteDataSource {
  Stream<List<WatchlistItemModel>> watchByUser(String uid);
  Stream<bool> watchIsSaved(String uid, int showId);
  Future<void> save(WatchlistItemModel item);
  Future<void> updateNote(String docId, String note);
  Future<void> delete(String docId);
}

class WatchlistRemoteDataSourceImpl implements WatchlistRemoteDataSource {
  WatchlistRemoteDataSourceImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(WatchlistItemModel.collection);

  @override
  Stream<List<WatchlistItemModel>> watchByUser(String uid) {
    return _collection.where('uid', isEqualTo: uid).snapshots().map((snapshot) {
      final items = snapshot.docs.map(WatchlistItemModel.fromDoc).toList();
      // Urutkan terbaru di atas (tanpa perlu composite index Firestore).
      items.sort((a, b) {
        final aTime = a.createdAt ?? DateTime.now();
        final bTime = b.createdAt ?? DateTime.now();
        return bTime.compareTo(aTime);
      });
      return items;
    });
  }

  @override
  Stream<bool> watchIsSaved(String uid, int showId) {
    return _collection
        .doc(WatchlistItemModel.docId(uid, showId))
        .snapshots()
        .map((doc) => doc.exists);
  }

  @override
  Future<void> save(WatchlistItemModel item) =>
      _collection.doc(item.id).set(item.toMap());

  @override
  Future<void> updateNote(String docId, String note) =>
      _collection.doc(docId).update({'note': note});

  @override
  Future<void> delete(String docId) => _collection.doc(docId).delete();
}
