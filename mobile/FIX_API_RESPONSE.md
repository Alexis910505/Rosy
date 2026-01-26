# Corrección del Modelo ApiResponse

## Problema
El modelo `ApiResponse<T>` genérico no podía generar código con Freezed + json_serializable porque los tipos genéricos requieren configuración especial.

## Solución
Se simplificó el modelo para que no use Freezed. Ahora es una clase simple que maneja tipos genéricos correctamente.

## Cambios Realizados

1. **Actualizado `pubspec.yaml`**:
   - `json_annotation: ^4.9.0` (antes era ^4.8.1)

2. **Simplificado `api_response.dart`**:
   - Eliminado Freezed
   - Implementación manual simple
   - Soporta tipos genéricos correctamente

## Próximos Pasos

Ejecuta build_runner de nuevo:

```bash
cd mobile
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

Los archivos `api_response.freezed.dart` y `api_response.g.dart` ya no se generarán (y se eliminarán si existen).

## Nota

Este modelo no se está usando actualmente en los repositories, así que el cambio no afecta la funcionalidad existente.

