import 'package:dio/dio.dart';

/// Servicio para convertir errores técnicos del servidor en mensajes amigables para el usuario
class ErrorHandler {
  /// Convierte una excepción en un mensaje amigable para el usuario
  static String getErrorMessage(dynamic error) {
    // Si es un DioException, manejarlo específicamente
    if (error is DioException) {
      return _handleDioException(error);
    }

    // Si es una cadena, intentar extraer información útil
    if (error is String) {
      return _handleStringError(error);
    }

    // Si es una Exception genérica
    if (error is Exception) {
      return _handleException(error);
    }

    // Error desconocido genérico
    return 'Ocurrió un error inesperado. Por favor, intenta nuevamente.';
  }

  /// Maneja errores de DioException
  static String _handleDioException(DioException error) {
    // Errores de conexión
    if (error.type == DioExceptionType.connectionTimeout) {
      return 'El tiempo de conexión se agotó. Verifica tu conexión a internet.';
    }
    if (error.type == DioExceptionType.receiveTimeout) {
      return 'El servidor tardó demasiado en responder. Intenta nuevamente.';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'No se pudo conectar al servidor. Verifica tu conexión a internet.';
    }
    if (error.type == DioExceptionType.sendTimeout) {
      return 'El tiempo de envío se agotó. Intenta nuevamente.';
    }

    // Errores de respuesta HTTP
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      switch (statusCode) {
        case 400:
          return _getUserFriendlyMessage(data, 'Los datos ingresados no son válidos. Verifica la información.');
        case 401:
          return 'Tu sesión ha expirado. Por favor, inicia sesión nuevamente.';
        case 403:
          return 'No tienes permisos para realizar esta acción.';
        case 404:
          return 'No se encontró la información solicitada.';
        case 409:
          // Para errores 409, verificar si es un error de horario ocupado específicamente
          final conflictMessage = _getUserFriendlyMessage(data, 'Ya existe un registro con esta información.');
          final lowerConflict = conflictMessage.toLowerCase();
          if (lowerConflict.contains('time slot') || 
              lowerConflict.contains('horario') ||
              lowerConflict.contains('booked') ||
              lowerConflict.contains('ocupado')) {
            return 'Este horario ya está ocupado. Por favor, selecciona otro horario disponible.';
          }
          return conflictMessage;
        case 422:
          return _getUserFriendlyMessage(data, 'Los datos ingresados no son válidos. Verifica la información.');
        case 500:
        case 502:
        case 503:
          return 'El servidor está experimentando problemas. Por favor, intenta más tarde.';
        default:
          return 'Ocurrió un error. Por favor, intenta nuevamente.';
      }
    }

    return 'Error de conexión. Verifica tu conexión a internet.';
  }

  /// Maneja errores en formato String
  static String _handleStringError(String error) {
    // Errores comunes del servidor que pueden venir como string
    final lowerError = error.toLowerCase();

    // Errores de autenticación
    if (lowerError.contains('unauthorized') || lowerError.contains('no autorizado')) {
      return 'Tu sesión ha expirado. Por favor, inicia sesión nuevamente.';
    }

    // Errores de validación
    if (lowerError.contains('validation') || lowerError.contains('validación')) {
      return 'Los datos ingresados no son válidos. Verifica la información.';
    }

    // Errores de conflicto
    if (lowerError.contains('conflict') || lowerError.contains('conflicto')) {
      return 'Ya existe un registro con esta información.';
    }

    // Errores de horario ocupado
    if (lowerError.contains('already booked') || 
        lowerError.contains('ya está ocupado') || 
        lowerError.contains('time slot') ||
        lowerError.contains('horario')) {
      return 'Este horario ya no está disponible. Por favor, selecciona otro horario.';
    }

    // Errores de conexión
    if (lowerError.contains('connection') || 
        lowerError.contains('conexión') ||
        lowerError.contains('network') ||
        lowerError.contains('internet')) {
      return 'Error de conexión. Verifica tu conexión a internet.';
    }

    // Errores de timeout
    if (lowerError.contains('timeout') || lowerError.contains('tiempo')) {
      return 'El tiempo de espera se agotó. Intenta nuevamente.';
    }

    // Si contiene información técnica, devolver mensaje genérico
    if (lowerError.contains('exception') || 
        lowerError.contains('error') ||
        lowerError.contains('dioexception')) {
      return 'Ocurrió un error. Por favor, intenta nuevamente.';
    }

    // Si no se puede determinar, devolver mensaje genérico
    return 'Ocurrió un error. Por favor, intenta nuevamente.';
  }

  /// Maneja excepciones genéricas
  static String _handleException(Exception error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('timeout')) {
      return 'El tiempo de espera se agotó. Intenta nuevamente.';
    }

    if (errorString.contains('connection') || errorString.contains('network')) {
      return 'Error de conexión. Verifica tu conexión a internet.';
    }

    return 'Ocurrió un error. Por favor, intenta nuevamente.';
  }

  /// Extrae mensaje amigable de la respuesta del servidor
  static String _getUserFriendlyMessage(dynamic data, String defaultMessage) {
    if (data is Map<String, dynamic>) {
      // Intentar obtener mensaje del error (estructura: error.message)
      final error = data['error'];
      if (error is Map<String, dynamic>) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) {
          // Convertir mensajes técnicos comunes a mensajes amigables
          final converted = _convertTechnicalMessage(message);
          // Si el mensaje contiene información sobre horarios ocupados, asegurar que se muestre correctamente
          if (message.toLowerCase().contains('time slot') || 
              message.toLowerCase().contains('already booked')) {
            return 'Este horario ya está ocupado. Por favor, selecciona otro horario disponible.';
          }
          return converted;
        }
      }

      // Intentar obtener mensaje directo
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return _convertTechnicalMessage(message);
      }
    }

    return defaultMessage;
  }

  /// Convierte mensajes técnicos comunes en mensajes amigables
  static String _convertTechnicalMessage(String message) {
    final lowerMessage = message.toLowerCase();

    // Errores de autenticación
    if (lowerMessage.contains('invalid credentials') || 
        lowerMessage.contains('credenciales inválidas') ||
        lowerMessage.contains('wrong password') ||
        lowerMessage.contains('contraseña incorrecta')) {
      return 'Email, teléfono o contraseña incorrectos. Verifica tus datos.';
    }

    if (lowerMessage.contains('user not found') || 
        lowerMessage.contains('usuario no encontrado')) {
      return 'No se encontró una cuenta con estos datos. Verifica tu información.';
    }

    // Errores de validación comunes
    if (lowerMessage.contains('email') && lowerMessage.contains('invalid')) {
      return 'El email ingresado no es válido.';
    }

    if (lowerMessage.contains('phone') && lowerMessage.contains('invalid')) {
      return 'El teléfono ingresado no es válido.';
    }

    if (lowerMessage.contains('password') && lowerMessage.contains('weak')) {
      return 'La contraseña es muy débil. Usa al menos 6 caracteres.';
    }

    // Errores de disponibilidad/horario ocupado
    if (lowerMessage.contains('time slot is already booked') ||
        lowerMessage.contains('time slot') && lowerMessage.contains('booked') ||
        lowerMessage.contains('horario ya está ocupado') ||
        lowerMessage.contains('not available') || 
        lowerMessage.contains('no disponible') ||
        lowerMessage.contains('already booked')) {
      return 'Este horario ya está ocupado. Por favor, selecciona otro horario disponible.';
    }

    // Si el mensaje parece técnico, devolver mensaje genérico
    if (lowerMessage.contains('error') || 
        lowerMessage.contains('exception') ||
        lowerMessage.contains('failed')) {
      return 'Ocurrió un error. Por favor, intenta nuevamente.';
    }

    // Si el mensaje parece amigable, devolverlo tal cual (limitado a 100 caracteres)
    if (message.length <= 100 && !lowerMessage.contains('stack') && !lowerMessage.contains('trace')) {
      return message;
    }

    return 'Ocurrió un error. Por favor, intenta nuevamente.';
  }
}


