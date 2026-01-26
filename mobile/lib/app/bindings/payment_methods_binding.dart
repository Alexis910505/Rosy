import 'package:get/get.dart';
import '../../data/repositories/payment_method_repository.dart';
import '../../presentation/controllers/payment_methods/payment_methods_controller.dart';

class PaymentMethodsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PaymentMethodRepository());
    Get.lazyPut(() => PaymentMethodsController());
  }
}

