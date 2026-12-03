import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../local/show_local_datasource.dart';
import '../remote/show_remote_datasource.dart';
import '../repository/show_repository.dart';

/// Mendaftarkan rantai DioClient → RemoteDataSource → Repository sekali saja.
class ShowRepositoryBinding {
  const ShowRepositoryBinding._();

  static void ensureRegistered() {
    if (!Get.isRegistered<DioClient>()) {
      Get.put<DioClient>(DioClient(), permanent: true);
    }
    if (!Get.isRegistered<ShowRemoteDataSource>()) {
      Get.put<ShowRemoteDataSource>(
        ShowRemoteDataSourceImpl(Get.find<DioClient>().dio),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ShowRepository>()) {
      Get.put<ShowRepository>(
        ShowRepositoryImpl(
          Get.find<ShowRemoteDataSource>(),
          Get.isRegistered<ShowLocalDataSource>()
              ? Get.find<ShowLocalDataSource>()
              : null,
        ),
        permanent: true,
      );
    }
  }
}
