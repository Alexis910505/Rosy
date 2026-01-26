import 'package:get/get.dart';
import '../../data/repositories/service_repository.dart';
import '../../data/repositories/appointment_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../presentation/controllers/services/services_controller.dart';
import '../../presentation/controllers/appointments/appointments_controller.dart';
import '../../presentation/controllers/profile/profile_controller.dart';

class MainNavigationBinding extends Bindings {
  @override
  void dependencies() {
    // Inicializar repositorios
    Get.lazyPut(() => ServiceRepository());
    Get.lazyPut(() => AppointmentRepository());
    Get.lazyPut(() => AuthRepository());
    
    // Inicializar controladores
    Get.lazyPut(() => ServicesController());
    // AppointmentsController se inicializará cuando sea necesario (en HomeView o AppointmentsView)
    Get.lazyPut(() => AppointmentsController());
    Get.lazyPut(() => ProfileController());
  }
}

