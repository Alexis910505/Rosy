// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'appointment.freezed.dart';
part 'appointment.g.dart';

@freezed
class Appointment with _$Appointment {
  const factory Appointment({
    required String id,
    @JsonKey(name: 'business_id') required String businessId,
    @JsonKey(name: 'user_id') String? userId,
    @JsonKey(name: 'staff_id') String? staffId, // Mantener para compatibilidad
    @JsonKey(name: 'provider_user_id') String? providerUserId, // Nuevo campo del backend
    required String date,
    @JsonKey(name: 'start_time') required String startTime,
    @JsonKey(name: 'end_time') required String endTime,
    required String status,
    @JsonKey(name: 'total_price') required double totalPrice,
    String? notes,
    Map<String, dynamic>? staff, // Mantener para compatibilidad
    Map<String, dynamic>? user, // Cliente
    Map<String, dynamic>? provider, // Empleado que atiende
    @JsonKey(name: 'appointment_services')
    List<Map<String, dynamic>>? appointmentServices,
  }) = _Appointment;

  factory Appointment.fromJson(Map<String, dynamic> json) =>
      _$AppointmentFromJson(_normalizeJson(json));

  static Map<String, dynamic> _normalizeJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    
    // Convertir total_price de String a num si es necesario
    if (normalized['total_price'] is String) {
      normalized['total_price'] = double.parse(normalized['total_price'] as String);
    }
    
    return normalized;
  }
}
