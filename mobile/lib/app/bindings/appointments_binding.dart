import 'package:get/get.dart';
import '../../data/repositories/appointment_repository.dart';
import '../../presentation/controllers/appointments/appointments_controller.dart';

class AppointmentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AppointmentRepository());
    Get.lazyPut(() => AppointmentsController());
  }
}

