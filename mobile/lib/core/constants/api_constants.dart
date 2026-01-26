class ApiConstants {
  // Para desarrollo/pruebas: usar ngrok
  // ⚠️ IMPORTANTE: Actualiza esta URL cuando reinicies ngrok
  static const String baseUrl = 'https://bilateral-nosebanded-erma.ngrok-free.dev/v1';
  static const String serverBaseUrl = 'https://bilateral-nosebanded-erma.ngrok-free.dev';
  
  // Para emulador Android local: 'http://10.0.2.2:3000/v1'
  // Para dispositivo físico local: 'http://[TU-IP]:3000/v1' (ej: 'http://192.168.1.100:3000/v1')
  // Para iOS Simulator local: 'http://localhost:3000/v1'
  // En producción: 'https://api.beautystyle.app/v1'
  
  // Endpoints
  static const String auth = '/auth';
  static const String register = '$auth/register';
  static const String login = '$auth/login';
  static const String me = '$auth/me';
  static const String businessCount = '$auth/business/count';
  static const String businesses = '$auth/businesses';
  
  static const String services = '/services';
  static const String appointments = '/appointments';
  static const String payments = '/payments';
  static const String paymentMethods = '/payment-methods';
  static const String availability = '/availability';
  static const String staff = '/staff';
  static const String users = '/users';
  
  // Helper para construir URLs completas de imágenes
  static String getImageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) {
      return '';
    }
    // Si ya es una URL completa, retornarla tal cual
    if (relativePath.startsWith('http://') || relativePath.startsWith('https://')) {
      return relativePath;
    }
    // Si es una ruta relativa, construir la URL completa
    return '$serverBaseUrl$relativePath';
  }
}

