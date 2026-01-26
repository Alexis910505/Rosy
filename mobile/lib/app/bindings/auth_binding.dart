import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../presentation/controllers/auth/login_controller.dart';
import '../../presentation/controllers/auth/register_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthRepository());
    Get.lazyPut(() => LoginController());
    Get.lazyPut(() => RegisterController());
  }
}

