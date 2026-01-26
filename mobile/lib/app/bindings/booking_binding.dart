import 'package:get/get.dart';
import '../../data/repositories/service_repository.dart';
import '../../data/repositories/availability_repository.dart';
import '../../data/repositories/appointment_repository.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/repositories/payment_method_repository.dart';
import '../../core/services/storage_service.dart';
import '../../presentation/controllers/booking/booking_controller.dart';

class BookingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ServiceRepository());
    Get.lazyPut(() => AvailabilityRepository());
    Get.lazyPut(() => AppointmentRepository());
    Get.lazyPut(() => PaymentRepository());
    Get.lazyPut(() => PaymentMethodRepository());
    Get.lazyPut(() => StorageService());
    Get.lazyPut(() => BookingController());
  }
}

