# Rosy Mobile - Flutter App

Aplicación móvil Flutter para el sistema de reservas Rosy.

## 🚀 Inicio Rápido

### Prerequisitos

- Flutter SDK 3.0.0 o superior
- Dart 3.0.0 o superior

### Instalación

```bash
cd mobile
flutter pub get
```

### Generar Código (Freezed)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Ejecutar

```bash
# Desarrollo
flutter run

# Android
flutter run -d android

# iOS
flutter run -d ios
```

## 📁 Estructura

```
lib/
├── main.dart
├── app/              # Configuración de la app
├── core/             # Constantes, servicios, tema
├── data/             # Modelos, repositories, API
└── presentation/     # Controllers y Views
```

## 🔧 Configuración

Edita `lib/core/constants/api_constants.dart` para cambiar la URL del backend:

```dart
static const String baseUrl = 'http://localhost:3000/v1';
// En producción: 'https://api.rosy.app/v1'
```

## 📝 Notas

- Los modelos usan Freezed para inmutabilidad
- GetX para gestión de estado y routing
- Dio para peticiones HTTP
- SharedPreferences para almacenamiento local

## 🐛 Troubleshooting

Si tienes errores de generación de código:

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

