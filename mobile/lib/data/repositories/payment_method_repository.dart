import 'package:dio/dio.dart';
import '../providers/api_client.dart';
import '../../core/constants/api_constants.dart';
import '../models/payment_method/payment_method.dart';

class PaymentMethodRepository {
  final _dio = ApiClient.dio;

  /// Obtiene todos los métodos de pago del usuario
  Future<List<PaymentMethod>> getAll() async {
    try {
      final response = await _dio.get(ApiConstants.paymentMethods);
      final List<dynamic> data =
          response.data is List ? response.data : response.data['data'] ?? [];
      return data.map((json) => PaymentMethod.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener métodos de pago: ${e.toString()}');
    }
  }

  /// Obtiene el método de pago por defecto
  Future<PaymentMethod?> getDefault() async {
    try {
      final response = await _dio.get('${ApiConstants.paymentMethods}/default');
      if (response.data == null) {
        return null;
      }
      return PaymentMethod.fromJson(response.data);
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return null;
      }
      throw Exception('Error al obtener método de pago por defecto: ${e.toString()}');
    }
  }

  /// Crea un nuevo método de pago
  Future<PaymentMethod> create({
    required String cardNumber,
    required String cardHolderName,
    required String expiry,
    required String cvv,
    bool isDefault = false,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.paymentMethods,
        data: {
          'cardNumber': cardNumber,
          'cardHolderName': cardHolderName,
          'expiry': expiry,
          'cvv': cvv,
          'is_default': isDefault,
        },
      );

      return PaymentMethod.fromJson(response.data);
    } catch (e) {
      String errorMessage = 'Error al crear método de pago';
      if (e is DioException) {
        if (e.response?.data != null) {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            errorMessage = errorData['message'] ?? 
                          errorData['error'] ?? 
                          (errorData['error'] is Map ? errorData['error']['message'] : null) ??
                          errorMessage;
          } else if (errorData is String) {
            errorMessage = errorData;
          }
        }
      }
      throw Exception(errorMessage);
    }
  }

  /// Actualiza un método de pago
  Future<PaymentMethod> update({
    required String id,
    String? expiry,
    String? cardHolderName,
    bool? isDefault,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (expiry != null) data['expiry'] = expiry;
      if (cardHolderName != null) data['cardHolderName'] = cardHolderName;
      if (isDefault != null) data['is_default'] = isDefault;
      if (isActive != null) data['is_active'] = isActive;

      final response = await _dio.patch(
        '${ApiConstants.paymentMethods}/$id',
        data: data,
      );

      return PaymentMethod.fromJson(response.data);
    } catch (e) {
      String errorMessage = 'Error al actualizar método de pago';
      if (e is DioException) {
        if (e.response?.data != null) {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            errorMessage = errorData['message'] ?? 
                          errorData['error'] ?? 
                          (errorData['error'] is Map ? errorData['error']['message'] : null) ??
                          errorMessage;
          }
        }
      }
      throw Exception(errorMessage);
    }
  }

  /// Elimina un método de pago
  Future<void> delete(String id) async {
    try {
      await _dio.delete('${ApiConstants.paymentMethods}/$id');
    } catch (e) {
      String errorMessage = 'Error al eliminar método de pago';
      if (e is DioException) {
        if (e.response?.data != null) {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            errorMessage = errorData['message'] ?? 
                          errorData['error'] ?? 
                          (errorData['error'] is Map ? errorData['error']['message'] : null) ??
                          errorMessage;
          }
        }
      }
      throw Exception(errorMessage);
    }
  }
}

