import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../remote/watchlist_remote_datasource.dart';
import '../repository/watchlist_repository.dart';

class WatchlistRepositoryBinding {
  const WatchlistRepositoryBinding._();

  static void ensureRegistered() {
    if (!Get.isRegistered<WatchlistRemoteDataSource>()) {
      Get.put<WatchlistRemoteDataSource>(
        WatchlistRemoteDataSourceImpl(FirebaseFirestore.instance),
        permanent: true,
      );
    }
    if (!Get.isRegistered<WatchlistRepository>()) {
      Get.put<WatchlistRepository>(
        WatchlistRepositoryImpl(Get.find<WatchlistRemoteDataSource>()),
        permanent: true,
      );
    }
  }
}
