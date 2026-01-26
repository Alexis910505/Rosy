import 'package:dio/dio.dart';
import '../providers/api_client.dart';

class TimeOffRepository {
  final _dio = ApiClient.dio;

  Future<List<Map<String, dynamic>>> getTimeOffs({String? userId}) async {
    try {
      final response = await _dio.get(
        '/time-offs',
        queryParameters: userId != null ? {'staff_id': userId} : null,
      );

      if (response.data is List) {
        return (response.data as List).cast<Map<String, dynamic>>();
      }

      if (response.data['data'] != null) {
        return (response.data['data'] as List).cast<Map<String, dynamic>>();
      }

      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createTimeOff({
    required String userId,
    required String startDate,
    required String endDate,
    String? startTime,
    String? endTime,
    String? reason,
    required String type, // 'vacation', 'break', 'unavailable'
  }) async {
    try {
      final response = await _dio.post(
        '/time-offs',
        data: {
          'user_id': userId,
          'start_date': startDate,
          'end_date': endDate,
          if (startTime != null && startTime.isNotEmpty) 'start_time': startTime,
          if (endTime != null && endTime.isNotEmpty) 'end_time': endTime,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
          'type': type,
        },
      );

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          final message = errorData['message'] ?? errorData['error'] ?? 'Error al crear tiempo de descanso';
          throw Exception(message);
        }
      }
      rethrow;
    }
  }

  Future<void> deleteTimeOff(String id) async {
    try {
      await _dio.delete('/time-offs/$id');
    } on DioException catch (e) {
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          final message = errorData['message'] ?? errorData['error'] ?? 'Error al eliminar tiempo de descanso';
          throw Exception(message);
        }
      }
      rethrow;
    }
  }
}
