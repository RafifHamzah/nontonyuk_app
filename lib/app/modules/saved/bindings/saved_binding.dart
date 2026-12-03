import 'package:get/get.dart';

import '../../../data/bindings/watchlist_repository_binding.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../controllers/saved_controller.dart';

class SavedBinding extends Bindings {
  @override
  void dependencies() {
    WatchlistRepositoryBinding.ensureRegistered();
    Get.lazyPut<SavedController>(
      () => SavedController(Get.find<WatchlistRepository>()),
    );
  }
}
