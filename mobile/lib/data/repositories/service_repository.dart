import '../providers/api_client.dart';
import '../models/service/service.dart';
import '../../core/constants/api_constants.dart';

class ServiceRepository {
  final _dio = ApiClient.dio;

  Future<List<Service>> getServices({String? category}) async {
    try {
      final response = await _dio.get(
        ApiConstants.services,
        queryParameters: category != null ? {'category': category} : null,
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) {
              try {
                return Service.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing service: $e');
                print('Service JSON: $json');
                rethrow;
              }
            })
            .toList();
      }

      if (response.data['data'] != null) {
        return (response.data['data'] as List)
            .map((json) {
              try {
                return Service.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                print('Error parsing service: $e');
                print('Service JSON: $json');
                rethrow;
              }
            })
            .toList();
      }

      return [];
    } catch (e) {
      print('Error getting services: $e');
      rethrow;
    }
  }

  Future<Service> getService(String id) async {
    final response = await _dio.get('${ApiConstants.services}/$id');
    return Service.fromJson(response.data);
  }

  Future<List<String>> getCategories() async {
    final response = await _dio.get('${ApiConstants.services}/categories');
    return List<String>.from(response.data);
  }
}

