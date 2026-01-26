import 'package:get/get.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/models/appointment/appointment.dart';
import '../../../core/services/error_handler.dart';
import '../../../core/services/storage_service.dart';

class AppointmentsController extends GetxController {
  final AppointmentRepository _repository = Get.find();
  final StorageService _storageService = Get.find();

  final RxList<Appointment> appointments = <Appointment>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAppointments();
  }

  Future<void> loadAppointments() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      // Obtener el rol y el ID del usuario
      final userRole = await _storageService.getUserRole();
      final userId = await _storageService.getUserId();
      
      // Si es empleado, filtrar por provider_user_id (citas donde él es el proveedor)
      // Si es cliente, filtrar por user_id (citas que él reservó)
      if (userRole == 'employee') {
        appointments.value = await _repository.getAppointments(
          providerUserId: userId,
        );
      } else {
        appointments.value = await _repository.getAppointments(
          userId: userId,
        );
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshAppointments() async {
    await loadAppointments();
  }

  Future<void> cancelAppointment(String id) async {
    try {
      await _repository.cancelAppointment(id);
      await loadAppointments();
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    }
  }
}

