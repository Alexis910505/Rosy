import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/models/user/user.dart';
import '../../../data/models/business/business.dart';
import '../../../data/models/appointment/appointment.dart';
import '../../../core/services/error_handler.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepository = Get.find();
  final AppointmentRepository _appointmentRepository = Get.find();

  final RxBool isLoading = true.obs;
  final Rx<User?> user = Rx<User?>(null);
  final Rx<Business?> business = Rx<Business?>(null);
  final RxString error = ''.obs;

  // Historial de citas completadas
  final RxList<Appointment> completedAppointments = <Appointment>[].obs;
  final RxBool isLoadingHistory = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserInfo();
    loadCompletedAppointments();
  }

  Future<void> loadUserInfo() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final userData = await _authRepository.getMe();
      
      if (userData != null) {
        user.value = User.fromJson(userData);
        
        // Si el usuario tiene información de la agencia en la respuesta
        if (userData['business'] != null) {
          business.value = Business.fromJson(userData['business']);
        }
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
      print('Error loading user info: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCompletedAppointments() async {
    try {
      isLoadingHistory.value = true;
      final allAppointments = await _appointmentRepository.getAppointments();
      // Filtrar solo las citas completadas
      completedAppointments.value = allAppointments
          .where((apt) => apt.status == 'completed')
          .toList()
        ..sort((a, b) {
          // Ordenar por fecha descendente (más recientes primero)
          final dateA = DateTime.parse(a.date);
          final dateB = DateTime.parse(b.date);
          return dateB.compareTo(dateA);
        });
    } catch (e) {
      print('Error loading completed appointments: $e');
    } finally {
      isLoadingHistory.value = false;
    }
  }
}

