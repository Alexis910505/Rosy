import 'package:get/get.dart';
import '../../data/providers/api_client.dart';
import '../../core/services/storage_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Inicializar servicios globales
    Get.put(ApiClient.dio, permanent: true);
    Get.put(StorageService(), permanent: true);
  }
}

