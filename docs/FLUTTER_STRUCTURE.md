# Estructura de Carpetas Flutter

Estructura limpia y escalable para la aplicación Flutter usando GetX.

## 📁 Estructura Completa

```
lib/
├── main.dart
├── app/
│   ├── app.dart                    # Configuración principal de la app
│   ├── routes/
│   │   ├── app_pages.dart         # Definición de todas las rutas
│   │   └── app_routes.dart        # Constantes de rutas
│   └── bindings/
│       └── initial_binding.dart   # Bindings iniciales
│
├── core/
│   ├── constants/
│   │   ├── api_constants.dart     # URLs, endpoints
│   │   ├── app_constants.dart     # Constantes generales
│   │   └── colors.dart            # Paleta de colores
│   ├── theme/
│   │   ├── app_theme.dart         # Tema de la app
│   │   └── text_styles.dart       # Estilos de texto
│   ├── utils/
│   │   ├── validators.dart        # Validadores de formularios
│   │   ├── date_formatter.dart    # Formateo de fechas
│   │   └── extensions.dart        # Extensiones útiles
│   └── services/
│       ├── storage_service.dart   # SharedPreferences wrapper
│       └── notification_service.dart # Push notifications
│
├── data/
│   ├── models/
│   │   ├── user/
│   │   │   ├── user.dart
│   │   │   └── user.freezed.dart
│   │   ├── service/
│   │   │   ├── service.dart
│   │   │   └── service.freezed.dart
│   │   ├── appointment/
│   │   │   ├── appointment.dart
│   │   │   └── appointment.freezed.dart
│   │   ├── staff/
│   │   │   ├── staff.dart
│   │   │   └── staff.freezed.dart
│   │   ├── availability/
│   │   │   ├── availability_slot.dart
│   │   │   └── availability_slot.freezed.dart
│   │   └── api_response/
│   │       ├── api_response.dart
│   │       └── api_response.freezed.dart
│   │
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   ├── service_repository.dart
│   │   ├── appointment_repository.dart
│   │   ├── staff_repository.dart
│   │   └── availability_repository.dart
│   │
│   └── providers/
│       ├── api_client.dart        # Dio client configurado
│       ├── interceptors/
│       │   ├── auth_interceptor.dart
│       │   └── error_interceptor.dart
│       └── endpoints/
│           └── api_endpoints.dart # Constantes de endpoints
│
├── domain/
│   └── usecases/
│       ├── auth/
│       │   ├── login_usecase.dart
│       │   └── register_usecase.dart
│       ├── appointment/
│       │   ├── create_appointment_usecase.dart
│       │   └── cancel_appointment_usecase.dart
│       └── availability/
│           └── get_availability_usecase.dart
│
├── presentation/
│   ├── controllers/
│   │   ├── auth/
│   │   │   ├── login_controller.dart
│   │   │   └── register_controller.dart
│   │   ├── services/
│   │   │   ├── services_controller.dart
│   │   │   └── service_detail_controller.dart
│   │   ├── appointments/
│   │   │   ├── appointments_controller.dart
│   │   │   ├── create_appointment_controller.dart
│   │   │   └── appointment_detail_controller.dart
│   │   ├── calendar/
│   │   │   └── calendar_controller.dart
│   │   └── availability/
│   │       └── availability_controller.dart
│   │
│   ├── views/
│   │   ├── splash/
│   │   │   └── splash_view.dart
│   │   ├── auth/
│   │   │   ├── login_view.dart
│   │   │   ├── register_view.dart
│   │   │   └── forgot_password_view.dart
│   │   ├── home/
│   │   │   └── home_view.dart
│   │   ├── services/
│   │   │   ├── services_view.dart
│   │   │   └── service_detail_view.dart
│   │   ├── appointments/
│   │   │   ├── appointments_view.dart
│   │   │   ├── create_appointment_view.dart
│   │   │   └── appointment_detail_view.dart
│   │   ├── calendar/
│   │   │   └── calendar_view.dart
│   │   └── profile/
│   │       └── profile_view.dart
│   │
│   └── widgets/
│       ├── common/
│       │   ├── app_button.dart
│       │   ├── app_text_field.dart
│       │   ├── loading_indicator.dart
│       │   └── error_widget.dart
│       ├── services/
│       │   ├── service_card.dart
│       │   └── service_list_item.dart
│       ├── appointments/
│       │   ├── appointment_card.dart
│       │   └── appointment_status_badge.dart
│       └── calendar/
│           ├── date_picker_widget.dart
│           └── time_slot_widget.dart
│
└── localization/
    ├── app_localizations.dart
    └── es_ES/
        └── app_localizations_es.dart
```

## 📦 Dependencias Principales (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management & Routing
  get: ^4.6.6
  
  # HTTP Client
  dio: ^5.4.0
  
  # Models (Inmutables)
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1
  
  # Storage
  shared_preferences: ^2.2.2
  
  # Utils
  intl: ^0.19.0
  flutter_localizations:
    sdk: flutter
  
  # UI
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.1
  
  # Notifications
  firebase_messaging: ^14.7.9
  flutter_local_notifications: ^16.3.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  
  # Code Generation
  build_runner: ^2.4.7
  freezed: ^2.4.6
  json_serializable: ^6.7.1
```

## 🏗️ Ejemplo de Archivos Clave

### 1. main.dart
```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/app.dart';
import 'app/bindings/initial_binding.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'BeautyStyle',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
      initialBinding: InitialBinding(),
      locale: const Locale('es', 'ES'),
      fallbackLocale: const Locale('es', 'ES'),
    );
  }
}
```

### 2. app/routes/app_routes.dart
```dart
class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String services = '/services';
  static const String serviceDetail = '/services/:id';
  static const String appointments = '/appointments';
  static const String createAppointment = '/appointments/create';
  static const String appointmentDetail = '/appointments/:id';
  static const String calendar = '/calendar';
  static const String profile = '/profile';
}
```

### 3. app/routes/app_pages.dart
```dart
import 'package:get/get.dart';
import '../../presentation/views/splash/splash_view.dart';
import '../../presentation/views/auth/login_view.dart';
// ... más imports

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    // ... más rutas
  ];
}
```

### 4. data/models/service/service.dart
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'service.freezed.dart';
part 'service.g.dart';

@freezed
class Service with _$Service {
  const factory Service({
    required String id,
    required String name,
    String? description,
    required double price,
    required int durationMin,
    String? category,
    String? imageUrl,
    @Default(true) bool isActive,
  }) = _Service;

  factory Service.fromJson(Map<String, dynamic> json) =>
      _$ServiceFromJson(json);
}
```

### 5. data/providers/api_client.dart
```dart
import 'package:dio/dio.dart';
import '../interceptors/auth_interceptor.dart';
import '../interceptors/error_interceptor.dart';
import '../../core/constants/api_constants.dart';

class ApiClient {
  static Dio get dio {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ));

    dio.interceptors.addAll([
      AuthInterceptor(),
      ErrorInterceptor(),
      LogInterceptor(requestBody: true, responseBody: true),
    ]);

    return dio;
  }
}
```

### 6. data/repositories/appointment_repository.dart
```dart
import 'package:get/get.dart';
import '../models/appointment/appointment.dart';
import '../providers/api_client.dart';
import '../providers/endpoints/api_endpoints.dart';

class AppointmentRepository {
  final _dio = ApiClient.dio;

  Future<List<Appointment>> getAppointments() async {
    final response = await _dio.get(ApiEndpoints.appointments);
    final List<dynamic> data = response.data['data'];
    return data.map((json) => Appointment.fromJson(json)).toList();
  }

  Future<Appointment> createAppointment(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiEndpoints.appointments, data: data);
    return Appointment.fromJson(response.data['data']);
  }

  Future<void> cancelAppointment(String id) async {
    await _dio.put('${ApiEndpoints.appointments}/$id/cancel');
  }
}
```

### 7. presentation/controllers/appointments/appointments_controller.dart
```dart
import 'package:get/get.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/models/appointment/appointment.dart';

class AppointmentsController extends GetxController {
  final AppointmentRepository _repository = Get.find();

  final RxList<Appointment> appointments = <Appointment>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAppointments();
  }

  Future<void> loadAppointments() async {
    try {
      isLoading.value = true;
      error.value = '';
      appointments.value = await _repository.getAppointments();
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshAppointments() async {
    await loadAppointments();
  }
}
```

## 🎨 Convenciones de Nombres

- **Controllers**: `*_controller.dart`
- **Views**: `*_view.dart`
- **Widgets**: `*_widget.dart` o `*_card.dart`
- **Models**: Nombre singular (ej: `service.dart`, no `services.dart`)
- **Repositories**: `*_repository.dart`
- **UseCases**: `*_usecase.dart`

## 🔄 Flujo de Datos

```
View → Controller → Repository → API Client → Backend
  ↑                                    ↓
  └─────────── Response ───────────────┘
```

1. **View**: UI y widgets
2. **Controller**: Lógica de negocio, estado (GetX)
3. **Repository**: Abstracción de datos
4. **API Client**: Dio configurado con interceptores
5. **Backend**: API REST

## 📝 Comandos Útiles

```bash
# Generar código (Freezed, JsonSerializable)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode (regenera automáticamente)
flutter pub run build_runner watch

# Limpiar y regenerar
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## 🚀 Próximos Pasos

1. Crear la estructura de carpetas
2. Configurar `pubspec.yaml` con dependencias
3. Crear modelos base (User, Service, Appointment)
4. Configurar API client con interceptores
5. Crear pantallas básicas (Login, Home, Services)
6. Implementar navegación con GetX
7. Conectar con backend

