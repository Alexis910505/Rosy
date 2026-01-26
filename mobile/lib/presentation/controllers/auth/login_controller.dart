import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/error_handler.dart';
//import '../../../core/services/storage_service.dart';

class LoginController extends GetxController {
  final AuthRepository _authRepository = Get.find();
  //final StorageService _storageService = Get.find();

  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  final emailOrPhoneController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void onClose() {
    emailOrPhoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // Detecta si el texto es email o teléfono
  bool _isEmail(String text) {
    final trimmed = text.trim();
    // Verificar que tenga @ y al menos un punto después del @
    if (trimmed.contains('@')) {
      final parts = trimmed.split('@');
      if (parts.length == 2 && parts[1].contains('.')) {
        return true;
      }
    }
    return false;
  }

  Future<void> login() async {
    try {
      isLoading.value = true;
      error.value = '';

      final emailOrPhone = emailOrPhoneController.text.trim();
      final password = passwordController.text.trim();

      if (emailOrPhone.isEmpty) {
        error.value = 'Ingresa tu email o teléfono';
        isLoading.value = false;
        return;
      }

      if (password.isEmpty) {
        error.value = 'Ingresa tu contraseña';
        isLoading.value = false;
        return;
      }

      final isEmail = _isEmail(emailOrPhone);
      
      print('🔐 LoginController - emailOrPhone: "$emailOrPhone"');
      print('🔐 LoginController - isEmail: $isEmail');
      print('🔐 LoginController - password length: ${password.length}');

      final result = await _authRepository.login(
        email: isEmail ? emailOrPhone : null,
        phone: !isEmail ? emailOrPhone : null,
        password: password,
      );

      if (result['access_token'] != null) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        error.value = 'Error al iniciar sesión';
      }
    } catch (e) {
      error.value = ErrorHandler.getErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }
}
