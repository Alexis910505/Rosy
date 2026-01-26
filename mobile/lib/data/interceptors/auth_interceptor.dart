import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../core/services/storage_service.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final storageService = Get.find<StorageService>();
      final token = await storageService.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
        print('AuthInterceptor - Token added to request: ${token.substring(0, 20)}...');
      } else {
        print('AuthInterceptor - No token available');
      }
    } catch (e) {
      print('AuthInterceptor - Error getting token: $e');
    }
    handler.next(options);
  }
}

