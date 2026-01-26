# 📱 Distribución de App iOS para Pruebas

Guía para distribuir tu app Flutter en iPhone para pruebas sin pasar por la App Store.

## 🎯 Opciones Disponibles

### Opción 1: TestFlight (Recomendado) ⭐

**Ventajas:**
- ✅ Fácil de usar para los testers
- ✅ No requiere conexión física
- ✅ Hasta 10,000 testers externos
- ✅ Actualizaciones automáticas

**Requisitos:**
- Cuenta de desarrollador de Apple ($99/año)
- Mac con Xcode
- App configurada para iOS

**Pasos:**

1. **Crear cuenta de desarrollador:**
   - https://developer.apple.com/programs/
   - Costo: $99 USD/año

2. **Configurar iOS en Flutter:**
   ```bash
   cd mobile
   flutter create --platforms=ios .
   ```

3. **Configurar certificados en Xcode:**
   - Abre `mobile/ios/Runner.xcworkspace` en Xcode
   - Ve a Signing & Capabilities
   - Selecciona tu equipo de desarrollo
   - Xcode generará los certificados automáticamente

4. **Build para TestFlight:**
   ```bash
   cd mobile
   flutter build ipa --release
   ```

5. **Subir a App Store Connect:**
   - Ve a https://appstoreconnect.apple.com
   - Crea una nueva app
   - Sube el archivo `.ipa` generado
   - Configura TestFlight
   - Invita a los testers por email

### Opción 2: Ad Hoc Distribution

**Ventajas:**
- ✅ No requiere App Store Connect
- ✅ Instalación directa

**Requisitos:**
- Cuenta de desarrollador de Apple ($99/año)
- Mac con Xcode
- UDID de cada iPhone (hasta 100 dispositivos)

**Pasos:**

1. **Obtener UDID de los iPhones:**
   - En el iPhone: Settings → General → About → Identifier (UDID)
   - O conecta el iPhone a Mac y ve a Xcode → Window → Devices

2. **Registrar dispositivos en Apple Developer:**
   - https://developer.apple.com/account/resources/devices/list
   - Agrega los UDIDs

3. **Crear perfil de distribución Ad Hoc:**
   - En Xcode: Runner → Signing & Capabilities
   - Selecciona "Ad Hoc" como método de distribución
   - Selecciona los dispositivos registrados

4. **Build Ad Hoc:**
   ```bash
   cd mobile
   flutter build ipa --release --export-method=ad-hoc
   ```

5. **Distribuir:**
   - Comparte el archivo `.ipa` con los testers
   - Pueden instalar vía:
     - iTunes (Windows/Mac)
     - AirDrop
     - Servicio de hosting (Firebase App Distribution, Diawi, etc.)

### Opción 3: Desarrollo Directo (Solo para desarrollo)

**Ventajas:**
- ✅ Gratis (no requiere cuenta de desarrollador)
- ✅ Rápido para pruebas locales

**Requisitos:**
- Mac con Xcode
- iPhone conectado por USB
- Solo funciona por 7 días (límite de desarrollo)

**Pasos:**

1. **Conectar iPhone a Mac:**
   - Conecta por USB
   - Confía en la computadora en el iPhone

2. **Ejecutar directamente:**
   ```bash
   cd mobile
   flutter run -d ios
   ```

3. **O instalar build:**
   ```bash
   flutter build ios --release
   # Luego en Xcode: Product → Archive → Distribute App → Development
   ```

### Opción 4: Firebase App Distribution (Alternativa)

**Ventajas:**
- ✅ Gratis
- ✅ Fácil distribución
- ✅ No requiere cuenta de desarrollador (pero sí para firmar)

**Requisitos:**
- Cuenta de Firebase
- Cuenta de desarrollador de Apple (para firmar)

**Pasos:**

1. **Configurar Firebase:**
   ```bash
   cd mobile
   flutter pub add firebase_app_distribution
   ```

2. **Build y subir:**
   ```bash
   flutter build ipa --release
   firebase appdistribution:distribute build/ios/ipa/*.ipa \
     --app YOUR_APP_ID \
     --groups "testers"
   ```

## 🚀 Guía Rápida: TestFlight (Recomendado)

### Paso 1: Configurar iOS

```bash
cd mobile
flutter create --platforms=ios .
```

### Paso 2: Configurar URL del Backend

Edita `mobile/lib/core/constants/api_constants.dart`:

```dart
class ApiConstants {
  // Usar ngrok para desarrollo/pruebas
  static const String baseUrl = 'https://bilateral-nosebanded-erma.ngrok-free.dev/v1';
  
  // O usar tu backend de producción cuando esté listo
  // static const String baseUrl = 'https://api.rosy.app/v1';
}
```

### Paso 3: Configurar en Xcode

1. Abre `mobile/ios/Runner.xcworkspace` en Xcode
2. Selecciona el proyecto "Runner"
3. Ve a "Signing & Capabilities"
4. Selecciona tu equipo de Apple Developer
5. Xcode configurará automáticamente los certificados

### Paso 4: Build para TestFlight

```bash
cd mobile
flutter build ipa --release
```

Esto generará: `build/ios/ipa/*.ipa`

### Paso 5: Subir a App Store Connect

1. Ve a https://appstoreconnect.apple.com
2. Crea una nueva app (si no existe)
3. Ve a TestFlight
4. Sube el archivo `.ipa` usando:
   - Xcode: Window → Organizer → Distribute App
   - O Transporter app de Apple
   - O `xcrun altool` desde terminal

### Paso 6: Invitar Testers

1. En App Store Connect → TestFlight
2. Agrega testers internos (hasta 100) o externos (hasta 10,000)
3. Envía invitaciones por email
4. Los testers recibirán un email con instrucciones

## 📋 Checklist para TestFlight

- [ ] Cuenta de desarrollador de Apple activa
- [ ] iOS configurado en Flutter (`flutter create --platforms=ios .`)
- [ ] Certificados configurados en Xcode
- [ ] URL del backend actualizada en `api_constants.dart`
- [ ] Build exitoso (`flutter build ipa --release`)
- [ ] App creada en App Store Connect
- [ ] Build subido a TestFlight
- [ ] Testers invitados

## 🔧 Configuración de la URL del Backend

Para que la app se conecte al backend vía ngrok:

1. **Edita `mobile/lib/core/constants/api_constants.dart`:**
   ```dart
   class ApiConstants {
     static const String baseUrl = 'https://bilateral-nosebanded-erma.ngrok-free.dev/v1';
   }
   ```

2. **Agrega header para ngrok (opcional):**
   Edita `mobile/lib/data/providers/api_client.dart`:
   ```dart
   final dio = Dio(BaseOptions(
     baseUrl: ApiConstants.baseUrl,
     headers: {
       'Content-Type': 'application/json',
       'Accept': 'application/json',
       'ngrok-skip-browser-warning': 'true', // Para saltar advertencia
     },
   ));
   ```

## ⚠️ Notas Importantes

### URL de Ngrok

- ⚠️ La URL de ngrok **cambia** cada vez que reinicias ngrok (plan gratuito)
- ✅ **Solución temporal:** Actualiza `api_constants.dart` cada vez que cambie
- ✅ **Solución permanente:** Usa un plan de pago de ngrok para URL fija, o despliega el backend en producción

### Certificados iOS

- Los certificados de desarrollo expiran después de 7 días
- Los certificados de distribución (TestFlight/Ad Hoc) duran 1 año
- Xcode renueva automáticamente los certificados

### Límites de TestFlight

- **Testers internos:** Hasta 100
- **Testers externos:** Hasta 10,000
- **Builds activos:** Hasta 100
- **Duración:** 90 días por build

## 🆘 Problemas Comunes

### "No iOS devices found"
- Conecta un iPhone por USB
- O usa simulador: `flutter run -d ios`

### "Signing for Runner requires a development team"
- Ve a Xcode → Signing & Capabilities
- Selecciona tu equipo de Apple Developer
- O crea una cuenta gratuita (limitada a 7 días)

### "Failed to build iOS app"
- Verifica que tengas Xcode instalado
- Ejecuta: `flutter doctor` para verificar configuración
- Limpia el proyecto: `flutter clean && flutter pub get`

## 📚 Recursos

- [Flutter iOS Setup](https://docs.flutter.dev/get-started/install/macos#ios-setup)
- [TestFlight Documentation](https://developer.apple.com/testflight/)
- [Apple Developer Program](https://developer.apple.com/programs/)
