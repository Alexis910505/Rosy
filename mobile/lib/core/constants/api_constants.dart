class ApiConstants {
  // Desarrollo local (emulador Android → host machine)
  // Backend en puerto 3002
  static const String baseUrl = 'http://10.0.2.2:3002/v1';
  static const String serverBaseUrl = 'http://10.0.2.2:3002';

  // Para dispositivo físico: 'http://[TU-IP]:3002/v1'
  // Para iOS Simulator: 'http://localhost:3002/v1'
  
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
