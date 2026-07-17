# Rosy Mobile - Flutter App

Aplicación móvil Flutter para el sistema de reservas Rosy.

## 📥 Clonar Solo Esta Carpeta

Si solo trabajas en la app móvil, puedes clonar únicamente esta carpeta:

```bash
# Crear un directorio vacío
mkdir rosy-mobile
cd rosy-mobile

# Inicializar git
git init

# Agregar el remote
git remote add origin https://github.com/Alexis910505/beautystyle.git

# Habilitar sparse checkout
git config core.sparseCheckout true

# Especificar qué carpetas incluir
echo "mobile/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
echo ".gitignore" >> .git/info/sparse-checkout
echo "README.md" >> .git/info/sparse-checkout

# Clonar solo lo especificado
git pull origin master
```

O simplemente clona el repositorio completo y trabaja solo en la carpeta `mobile/`.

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
static const String baseUrl = 'http://10.0.2.2:3002/v1'; // Emulador Android
// static const String baseUrl = 'http://localhost:3002/v1'; // iOS Simulator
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

