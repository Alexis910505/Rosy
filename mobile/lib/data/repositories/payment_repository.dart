import 'package:dio/dio.dart';
import '../providers/api_client.dart';
import '../../core/constants/api_constants.dart';

class PaymentRepository {
  final _dio = ApiClient.dio;

  /// Valida una tarjeta de crédito con el backend
  /// Esto verifica el formato usando el algoritmo de Luhn y otras validaciones
  /// NOTA: Para verificar que la tarjeta existe realmente, se necesita
  /// integrar con un servicio de pago como Stripe, PayPal, etc.
  Future<Map<String, dynamic>> validateCard({
    required String cardNumber,
    required String cardHolderName,
    required String expiry,
    required String cvv,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.payments}/validate-card',
        data: {
          'cardNumber': cardNumber,
          'cardHolderName': cardHolderName,
          'expiry': expiry,
          'cvv': cvv,
        },
      );

      return response.data;
    } catch (e) {
      // Extraer mensaje de error del backend si está disponible
      String errorMessage = 'Error al validar la tarjeta';
      if (e is DioException) {
        if (e.response?.data != null) {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            if (errorData['error'] is Map<String, dynamic>) {
              errorMessage = errorData['error']['message'] ?? errorMessage;
            } else {
              errorMessage = errorData['message'] ?? 
                            errorData['error'] ?? 
                            errorMessage;
            }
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
}

