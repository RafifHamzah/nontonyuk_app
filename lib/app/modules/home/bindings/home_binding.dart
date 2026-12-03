import 'package:get/get.dart';

import '../../../data/bindings/show_repository_binding.dart';
import '../../../data/repository/show_repository.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    ShowRepositoryBinding.ensureRegistered();
    Get.lazyPut<HomeController>(
      () => HomeController(Get.find<ShowRepository>()),
    );
  }
}
