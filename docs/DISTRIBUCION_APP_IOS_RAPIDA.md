# 📱 Guía Rápida: Distribuir App iOS para Pruebas

## 🎯 Opción Recomendada: TestFlight

La forma más fácil de distribuir tu app en iPhone para pruebas.

### ✅ Requisitos

1. **Cuenta de desarrollador de Apple** ($99 USD/año)
   - https://developer.apple.com/programs/
   - Necesario para firmar la app

2. **Mac con Xcode** (gratis)
   - Descarga desde Mac App Store
   - Necesario para compilar iOS

3. **iPhone de los testers** (cualquier iPhone)

### 🚀 Pasos Rápidos

#### 1. Configurar iOS en Flutter

```bash
cd mobile
flutter create --platforms=ios .
```

#### 2. Actualizar URL del Backend

Ya está actualizado en `api_constants.dart` para usar ngrok:
```dart
static const String baseUrl = 'https://bilateral-nosebanded-erma.ngrok-free.dev/v1';
```

⚠️ **Si reinicias ngrok**, actualiza esta URL.

#### 3. Abrir en Xcode

```bash
cd mobile/ios
open Runner.xcworkspace
```

#### 4. Configurar Certificados

1. En Xcode, selecciona el proyecto "Runner"
2. Ve a "Signing & Capabilities"
3. Selecciona tu equipo de Apple Developer
4. Xcode configurará automáticamente

#### 5. Build para TestFlight

```bash
cd mobile
flutter build ipa --release
```

Esto generará: `build/ios/ipa/*.ipa`

#### 6. Subir a App Store Connect

**Opción A: Desde Xcode (Recomendado)**
1. Abre Xcode → Window → Organizer
2. Selecciona tu build
3. Click "Distribute App"
4. Selecciona "App Store Connect"
5. Sigue el asistente

**Opción B: Desde Terminal**
```bash
xcrun altool --upload-app \
  --type ios \
  --file build/ios/ipa/*.ipa \
  --apiKey YOUR_API_KEY \
  --apiIssuer YOUR_ISSUER_ID
```

#### 7. Configurar TestFlight

1. Ve a https://appstoreconnect.apple.com
2. Selecciona tu app → TestFlight
3. Espera a que el build se procese (10-30 min)
4. Agrega testers:
   - **Internos:** Hasta 100 (miembros de tu equipo)
   - **Externos:** Hasta 10,000 (cualquier persona)
5. Envía invitaciones por email

### 📧 Invitar Testers

1. En TestFlight → Testers
2. Click "+" → Agregar tester
3. Ingresa el email del tester
4. El tester recibirá un email con:
   - Link para descargar TestFlight app
   - Código de invitación
   - Instrucciones de instalación

### 📱 Para los Testers

1. **Descargar TestFlight:**
   - App Store → Buscar "TestFlight" → Instalar

2. **Aceptar invitación:**
   - Abrir el email de invitación en el iPhone
   - Click en "View in TestFlight"
   - O abrir TestFlight app y usar el código

3. **Instalar la app:**
   - TestFlight mostrará tu app
   - Click "Install"
   - La app se instalará como cualquier otra

## 🔄 Actualizar la App

Cuando hagas cambios:

1. **Actualizar versión** en `pubspec.yaml`:
   ```yaml
   version: 1.0.1+2  # Incrementa el número
   ```

2. **Build nuevo:**
   ```bash
   flutter build ipa --release
   ```

3. **Subir a TestFlight** (mismo proceso)

4. **Los testers recibirán notificación** de actualización automáticamente

## ⚠️ Importante: URL de Ngrok

Si reinicias ngrok, la URL cambia. Debes:

1. **Actualizar `api_constants.dart`:**
   ```dart
   static const String baseUrl = 'https://[NUEVA-URL].ngrok-free.dev/v1';
   ```

2. **Rebuild y subir nuevo build a TestFlight**

3. **Los testers actualizarán automáticamente** cuando abran TestFlight

## 🆘 Problemas Comunes

### "No iOS devices found"
- Solo necesitas Mac para compilar
- Los testers no necesitan conectar sus iPhones

### "Signing requires development team"
- Necesitas cuenta de desarrollador de Apple
- O usa cuenta gratuita (limitada a 7 días)

### "Failed to build"
- Verifica: `flutter doctor` para ver qué falta
- Asegúrate de tener Xcode instalado
- Limpia: `flutter clean && flutter pub get`

## 📋 Checklist

- [ ] Cuenta de desarrollador de Apple ($99/año)
- [ ] Mac con Xcode instalado
- [ ] iOS configurado en Flutter
- [ ] URL del backend actualizada (ngrok)
- [ ] Certificados configurados en Xcode
- [ ] Build exitoso (`flutter build ipa --release`)
- [ ] App creada en App Store Connect
- [ ] Build subido a TestFlight
- [ ] Testers invitados

## 💡 Alternativas (si no tienes cuenta de desarrollador)

### Opción 1: Desarrollo Directo (7 días)
- Conecta iPhone a Mac
- `flutter run -d ios`
- Solo funciona por 7 días

### Opción 2: Usar Android
- Android es más fácil para pruebas
- Puedes generar APK y compartirlo directamente
- No requiere cuenta de desarrollador

### Opción 3: Esperar a Producción
- Cuando el backend esté en producción
- Publicar en App Store
- Todos pueden descargar

## 📚 Más Información

Ver `docs/DISTRIBUCION_APP_IOS.md` para guía completa con todas las opciones.
