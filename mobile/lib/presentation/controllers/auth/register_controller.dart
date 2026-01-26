import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/models/business/business.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/error_handler.dart';

class RegisterController extends GetxController {
  final AuthRepository _authRepository = Get.find();

  final RxBool isLoading = false.obs;
  final RxBool isLoadingBusinesses = true.obs;
  final RxString error = ''.obs;
  final RxList<Business> businesses = <Business>[].obs;
  final Rx<Business?> selectedBusiness = Rx<Business?>(null);

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadBusinesses();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> _loadBusinesses() async {
    try {
      isLoadingBusinesses.value = true;
      final businessesList = await _authRepository.getAllBusinesses();
      businesses.value = businessesList;
      
      // Si hay solo una agencia, seleccionarla automáticamente
      if (businessesList.length == 1) {
        selectedBusiness.value = businessesList.first;
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoadingBusinesses.value = false;
    }
  }

  void selectBusiness(Business? business) {
    selectedBusiness.value = business;
  }

  Future<void> register() async {
    try {
      isLoading.value = true;
      error.value = '';

      // Si no hay agencia seleccionada, verificar si hay solo una disponible
      if (selectedBusiness.value == null) {
        if (businesses.length == 1) {
          selectedBusiness.value = businesses.first;
        } else {
          error.value = 'Selecciona una agencia';
          isLoading.value = false;
          return;
        }
      }

      final email = emailController.text.trim();
      final phone = phoneController.text.trim();
      
      if (phone.isEmpty) {
        error.value = 'El teléfono es obligatorio';
        isLoading.value = false;
        return;
      }

      final result = await _authRepository.register(
        name: nameController.text,
        email: email.isNotEmpty ? email : null,
        phone: phone,
        password: passwordController.text,
        businessCode: selectedBusiness.value!.code,
      );

      if (result['access_token'] != null) {
        isLoading.value = false; // Detener loading antes de navegar
        Get.offAllNamed(AppRoutes.home);
      } else {
        error.value = 'Error al registrarse';
        isLoading.value = false;
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
      isLoading.value = false;
    }
  }
}

