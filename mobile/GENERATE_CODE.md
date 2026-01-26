# Generar Código Freezed

Los modelos usan Freezed, por lo que necesitas generar el código antes de compilar.

## Comando

```bash
cd mobile
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## Si hay errores

```bash
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

## Watch Mode (desarrollo)

Para regenerar automáticamente cuando cambies los modelos:

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## Archivos que se generarán

- `lib/data/models/**/*.freezed.dart`
- `lib/data/models/**/*.g.dart`

Estos archivos NO deben editarse manualmente.

