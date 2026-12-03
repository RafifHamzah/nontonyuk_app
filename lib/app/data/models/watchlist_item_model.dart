import 'package:cloud_firestore/cloud_firestore.dart';

import 'show_model.dart';

/// Dokumen watchlist di Cloud Firestore (koleksi `watchlist`).
///
/// Setiap dokumen menyimpan `uid` pemilik sehingga daftar bisa disaring
/// per akun dan dilindungi Firestore Security Rules.
class WatchlistItemModel {
  static const collection = 'watchlist';

  final String id;
  final String uid;
  final int showId;
  final String name;
  final String imageUrl;
  final List<String> genres;
  final double? rating;
  final String premiered;
  final String status;
  final String network;
  final String summary;
  final String note;
  final DateTime? createdAt;

  const WatchlistItemModel({
    required this.id,
    required this.uid,
    required this.showId,
    required this.name,
    this.imageUrl = '',
    this.genres = const [],
    this.rating,
    this.premiered = '',
    this.status = '',
    this.network = '',
    this.summary = '',
    this.note = '',
    this.createdAt,
  });

  /// ID dokumen deterministik agar satu serial tidak tersimpan dua kali.
  static String docId(String uid, int showId) => '${uid}_$showId';

  factory WatchlistItemModel.fromShow({
    required String uid,
    required ShowModel show,
    required String note,
  }) {
    return WatchlistItemModel(
      id: docId(uid, show.id),
      uid: uid,
      showId: show.id,
      name: show.name,
      imageUrl: show.imageMedium,
      genres: show.genres,
      rating: show.rating,
      premiered: show.premiered,
      status: show.status,
      network: show.network,
      summary: show.summary,
      note: note,
    );
  }

  factory WatchlistItemModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const {};
    return WatchlistItemModel(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      showId: (data['showId'] as num?)?.toInt() ?? 0,
      name: data['name'] as String? ?? 'Tanpa Judul',
      imageUrl: data['imageUrl'] as String? ?? '',
      genres: (data['genres'] as List?)?.whereType<String>().toList() ?? [],
      rating: (data['rating'] as num?)?.toDouble(),
      premiered: data['premiered'] as String? ?? '',
      status: data['status'] as String? ?? '',
      network: data['network'] as String? ?? '',
      summary: data['summary'] as String? ?? '',
      note: data['note'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'showId': showId,
    'name': name,
    'imageUrl': imageUrl,
    'genres': genres,
    'rating': rating,
    'premiered': premiered,
    'status': status,
    'network': network,
    'summary': summary,
    'note': note,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// Bentuk kembali ShowModel agar item watchlist bisa membuka halaman Detail.
  ShowModel toShow() => ShowModel(
    id: showId,
    name: name,
    genres: genres,
    rating: rating,
    premiered: premiered,
    status: status,
    network: network,
    summary: summary,
    imageMedium: imageUrl,
    imageOriginal: imageUrl,
  );
}
