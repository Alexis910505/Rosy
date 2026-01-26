import 'package:get/get.dart';
import '../../data/repositories/service_repository.dart';
import '../../presentation/controllers/services/services_controller.dart';

class ServicesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ServiceRepository());
    Get.lazyPut(() => ServicesController());
  }
}

