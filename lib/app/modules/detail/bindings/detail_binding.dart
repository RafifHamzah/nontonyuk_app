import 'package:get/get.dart';

import '../../../data/bindings/show_repository_binding.dart';
import '../../../data/bindings/watchlist_repository_binding.dart';
import '../../../data/repository/show_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../controllers/detail_controller.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    ShowRepositoryBinding.ensureRegistered();
    WatchlistRepositoryBinding.ensureRegistered();
    Get.lazyPut<DetailController>(
      () => DetailController(
        Get.find<ShowRepository>(),
        Get.find<WatchlistRepository>(),
      ),
    );
  }
}
