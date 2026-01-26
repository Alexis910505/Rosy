import '../providers/api_client.dart';
import '../../core/constants/api_constants.dart';

class AvailabilitySlot {
  final String startTime;
  final String endTime;
  final String providerUserId;
  final String providerName;
  final bool available;
  final String? reason;

  AvailabilitySlot({
    required this.startTime,
    required this.endTime,
    required this.providerUserId,
    required this.providerName,
    required this.available,
    this.reason,
  });

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      providerUserId: json['provider_user_id'] as String,
      providerName: json['provider_name'] as String,
      available: json['available'] as bool? ?? true,
      reason: json['reason'] as String?,
    );
  }
}

class AvailabilityResponse {
  final String date;
  final String serviceId;
  final List<AvailabilitySlot> slots;

  AvailabilityResponse({
    required this.date,
    required this.serviceId,
    required this.slots,
  });

  factory AvailabilityResponse.fromJson(Map<String, dynamic> json) {
    return AvailabilityResponse(
      date: json['date'] as String,
      serviceId: json['service_id'] as String,
      slots: (json['slots'] as List<dynamic>?)
              ?.map((slot) => AvailabilitySlot.fromJson(slot as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class AvailabilityRepository {
  final _dio = ApiClient.dio;

  Future<AvailabilityResponse> getAvailability({
    required String date,
    required String serviceId,
    String? providerUserId,
  }) async {
    // El business_id se obtiene automáticamente del token JWT en el backend
    // No necesitamos enviarlo como query parameter
    final queryParams = {
      'date': date,
      'service_id': serviceId,
      if (providerUserId != null) 'provider_user_id': providerUserId,
    };

    print('AvailabilityRepository - Requesting availability:');
    print('  date: $date');
    print('  serviceId: $serviceId');
    print('  providerUserId: $providerUserId');

    final response = await _dio.get(
      ApiConstants.availability,
      queryParameters: queryParams,
    );

    final result = AvailabilityResponse.fromJson(response.data);
    print('AvailabilityRepository - Response: ${result.slots.length} slots');
    
    return result;
  }

  // Obtener empleados que ofrecen un servicio específico
  // Esto se hace llamando a availability sin provider_user_id para obtener la lista
  Future<List<String>> getProvidersForService({
    required String date,
    required String serviceId,
  }) async {
    final availability = await getAvailability(
      date: date,
      serviceId: serviceId,
    );

    // Extraer IDs únicos de empleados de los slots
    final providerIds = availability.slots
        .where((slot) => slot.available)
        .map((slot) => slot.providerUserId)
        .toSet()
        .toList();

    return providerIds;
  }
}

