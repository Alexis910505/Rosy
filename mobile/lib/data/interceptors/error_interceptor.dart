import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../core/services/error_handler.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Usar ErrorHandler para convertir el error técnico en mensaje amigable
    final message = ErrorHandler.getErrorMessage(err);

    Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);

    handler.next(err);
  }
}

