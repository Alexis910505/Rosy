import 'dart:convert';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../providers/api_client.dart';
import '../models/business/business.dart';
import '../../core/constants/api_constants.dart';
import '../../core/services/storage_service.dart';

class AuthRepository {
  final _dio = ApiClient.dio;
  final _storageService = Get.find<StorageService>();

  Future<int> getBusinessCount() async {
    try {
      final response = await _dio.get(ApiConstants.businessCount);
      return response.data['count'] ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<List<Business>> getAllBusinesses() async {
    try {
      final response = await _dio.get(ApiConstants.businesses);
      final List<dynamic> data =
          response.data is List ? response.data : response.data['data'] ?? [];
      return data.map((json) => Business.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String password,
    String? businessCode,
    String? email,
    String? phone,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.register,
        data: {
          'name': name,
          'password': password,
          if (businessCode != null && businessCode.isNotEmpty)
            'business_code': businessCode,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
        },
      );

      final data = response.data;
      if (data['access_token'] != null) {
        await _storageService.saveToken(data['access_token']);
        if (data['user']?['business_id'] != null) {
          await _storageService.saveBusinessId(data['user']['business_id']);
        }
        if (data['user']?['id'] != null) {
          await _storageService.saveUserId(data['user']['id']);
        }
        if (data['user']?['role'] != null) {
          await _storageService.saveUserRole(data['user']['role']);
        }
      }

      return data;
    } catch (e) {
      // Extraer mensaje de error del backend si está disponible
      String errorMessage = 'Error al registrarse';
      if (e is DioException) {
        if (e.response?.data != null) {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            errorMessage =
                errorData['message'] ?? errorData['error'] ?? errorMessage;
          } else if (errorData is String) {
            errorMessage = errorData;
          }
        } else {
          errorMessage = e.message ?? errorMessage;
        }
      }
      throw Exception(errorMessage);
    }
  }

  Future<Map<String, dynamic>> login({
    required String password,
    String? email,
    String? phone,
  }) async {
    // Validar que al menos email o phone esté presente
    if (email == null && phone == null) {
      throw Exception('Email o teléfono es requerido');
    }

    // Construir el objeto data asegurándonos de incluir los campos correctamente
    // Limpiar la contraseña: eliminar espacios y caracteres de control
    final cleanPassword =
        password.trim().replaceAll(RegExp(r'[\r\n\t\f\v]'), '');
    print('🔐 AuthRepository - Password original length: ${password.length}');
    print('🔐 AuthRepository - Password clean length: ${cleanPassword.length}');
    print(
        '🔐 AuthRepository - Password clean (JSON): ${jsonEncode(cleanPassword)}');

    final Map<String, dynamic> requestData = {
      'password': cleanPassword,
    };

    if (email != null && email.isNotEmpty) {
      final cleanEmail = email.trim().toLowerCase();
      requestData['email'] = cleanEmail;
      print('🔐 Login - Email original: "$email"');
      print('🔐 Login - Email limpio: "$cleanEmail"');
    }

    if (phone != null && phone.isNotEmpty) {
      final cleanPhone = phone.trim().replaceAll(RegExp(r'[^0-9+]'), '');
      requestData['phone'] = cleanPhone;
      print('🔐 Login - Phone original: "$phone"');
      print('🔐 Login - Phone limpio: "$cleanPhone"');
    }

    print('🔐 Login - Request data: $requestData');

    final response = await _dio.post(
      ApiConstants.login,
      data: requestData,
    );

    final data = response.data;
    if (data['access_token'] != null) {
      await _storageService.saveToken(data['access_token']);
      if (data['user']?['business_id'] != null) {
        await _storageService.saveBusinessId(data['user']['business_id']);
      }
      if (data['user']?['id'] != null) {
        await _storageService.saveUserId(data['user']['id']);
      }
      if (data['user']?['role'] != null) {
        await _storageService.saveUserRole(data['user']['role']);
        print('🔐 Rol guardado: ${data['user']['role']}');
      } else {
        print('⚠️ No se encontró rol en la respuesta del login');
        print('🔐 Respuesta completa: $data');
      }
    }

    return data;
  }

  Future<void> logout() async {
    await _storageService.clearAll();
  }

  Future<Map<String, dynamic>?> getMe() async {
    try {
      final response = await _dio.get(ApiConstants.me);
      return response.data;
    } catch (e) {
      return null;
    }
  }
}
