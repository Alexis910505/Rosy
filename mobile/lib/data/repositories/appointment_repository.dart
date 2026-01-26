import 'package:dio/dio.dart';
import '../providers/api_client.dart';
import '../models/appointment/appointment.dart';
import '../../core/constants/api_constants.dart';

class AppointmentRepository {
  final _dio = ApiClient.dio;

  Future<List<Appointment>> getAppointments({
    String? userId,
    String? providerUserId,
  }) async {
    final response = await _dio.get(
      ApiConstants.appointments,
      queryParameters: {
        if (userId != null) 'user_id': userId,
        if (providerUserId != null) 'provider_user_id': providerUserId,
      },
    );

    if (response.data is List) {
      return (response.data as List)
          .map((json) => Appointment.fromJson(json))
          .toList();
    }

    return (response.data['data'] as List)
        .map((json) => Appointment.fromJson(json))
        .toList();
  }

  Future<Appointment> getAppointment(String id) async {
    final response = await _dio.get('${ApiConstants.appointments}/$id');
    return Appointment.fromJson(response.data);
  }

  Future<Appointment> createAppointment({
    required String staffId,
    required String date,
    required String startTime,
    List<String>? serviceIds, // Opcional para time-offs
    String? locationId,
    String? notes,
    String? userId, // Opcional para empleados que crean citas para clientes
    String? endTime, // Opcional para time-offs
    String? timeOffType, // 'vacation', 'break', 'unavailable' - solo para time-offs
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.appointments,
        data: {
          'provider_user_id': staffId, // El backend espera provider_user_id, no staff_id
          'date': date,
          'start_time': startTime,
          if (serviceIds != null && serviceIds.isNotEmpty) 'service_ids': serviceIds,
          if (locationId != null) 'location_id': locationId,
          if (notes != null) 'notes': notes,
          if (userId != null) 'user_id': userId,
          if (endTime != null) 'end_time': endTime,
          if (timeOffType != null) 'time_off_type': timeOffType,
        },
      );

      // El backend puede devolver el objeto directamente o dentro de 'data'
      final responseData = response.data;
      
      // Convertir el objeto a Map si es necesario
      Map<String, dynamic> appointmentJson;
      
      if (responseData is Map<String, dynamic>) {
        // Si tiene 'data', usar ese, sino usar el objeto completo
        final appointmentData = responseData['data'] ?? responseData;
        if (appointmentData is Map<String, dynamic>) {
          appointmentJson = appointmentData;
        } else {
          throw Exception('Respuesta inválida: se esperaba un objeto pero se recibió ${appointmentData.runtimeType}');
        }
      } else if (responseData is List) {
        // Si es una lista, tomar el primer elemento (no debería pasar, pero por seguridad)
        if (responseData.isNotEmpty && responseData.first is Map<String, dynamic>) {
          appointmentJson = responseData.first as Map<String, dynamic>;
        } else {
          throw Exception('Respuesta inválida: se recibió una lista vacía o con formato incorrecto');
        }
      } else {
        throw Exception('Respuesta inválida del servidor: tipo ${responseData.runtimeType}');
      }
      
      // Convertir date de Date a String si es necesario
      if (appointmentJson['date'] is DateTime) {
        final date = appointmentJson['date'] as DateTime;
        appointmentJson['date'] = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      } else if (appointmentJson['date'] is String) {
        // Ya está en formato String, no hacer nada
      } else {
        // Intentar convertir si es otro formato
        try {
          final dateStr = appointmentJson['date'].toString();
          appointmentJson['date'] = dateStr;
        } catch (e) {
          throw Exception('Error al convertir fecha: ${appointmentJson['date']}');
        }
      }
      
      return Appointment.fromJson(appointmentJson);
    } catch (e) {
      // Extraer mensaje de error del backend si está disponible
      String errorMessage = 'Error al crear la cita';
      if (e is DioException) {
        if (e.response?.data != null) {
          final errorData = e.response!.data;
          if (errorData is Map<String, dynamic>) {
            // Intentar extraer el mensaje de error del backend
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

  Future<void> cancelAppointment(String id) async {
    try {
      await _dio.delete('${ApiConstants.appointments}/$id/cancel');
    } on DioException catch (e) {
      String errorMessage = 'Error al cancelar la cita';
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
      throw Exception(errorMessage);
    }
  }
}

