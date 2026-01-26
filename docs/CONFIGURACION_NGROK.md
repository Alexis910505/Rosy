# 🔗 Configuración con Ngrok

Guía para usar ngrok para exponer el backend localmente a internet.

## 📋 ¿Qué es Ngrok?

Ngrok crea un túnel seguro que expone tu aplicación local a internet, permitiendo:
- ✅ Probar el backend desde cualquier lugar
- ✅ Conectar el frontend desplegado con el backend local
- ✅ Compartir la API temporalmente
- ✅ Desarrollo y testing en producción

## 🚀 Configuración Actual

Tu backend está configurado en:
```
https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

## ⚙️ Configuración del Backend

### 1. Instalar Ngrok

```bash
# Windows (con Chocolatey)
choco install ngrok

# O descarga desde: https://ngrok.com/download
```

### 2. Iniciar Ngrok

```bash
# Inicia tu backend local
cd backend
npm run start:dev

# En otra terminal, inicia ngrok
ngrok http 3000
```

### 3. Obtener URL

Ngrok mostrará una URL como:
```
Forwarding: https://bilateral-nosebanded-erma.ngrok-free.dev -> http://localhost:3000
```

### 4. Configurar Backend

El backend ya está configurado para aceptar requests desde ngrok. El CORS permite:
- URLs de ngrok (ngrok-free.app, ngrok-free.dev)
- Localhost para desarrollo
- Orígenes configurados en `ALLOWED_ORIGINS`

## 🌐 Configuración del Backoffice

### Opción 1: Variable de Entorno Local

Crea `backoffice/.env.local`:

```env
NEXT_PUBLIC_API_URL=https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

### Opción 2: Variable de Entorno en Vercel

Si el backoffice está desplegado en Vercel:

1. Ve a tu proyecto en Vercel
2. Settings > Environment Variables
3. Agrega:
   ```
   NEXT_PUBLIC_API_URL = https://bilateral-nosebanded-erma.ngrok-free.dev/v1
   ```
4. Redeploy

## ⚠️ Consideraciones Importantes

### URLs Temporales

**Ngrok genera URLs temporales que cambian:**
- URLs gratuitas cambian cada vez que reinicias ngrok
- Para desarrollo: está bien
- Para producción: **NO recomendado**

### Planes de Ngrok

1. **Gratuito:**
   - URL cambia en cada reinicio
   - Límite de conexiones
   - Perfecto para desarrollo/testing

2. **Pago:**
   - URL fija (dominio personalizado)
   - Sin límites
   - Para producción temporal

### Alternativa para Producción

Para producción permanente, usa:
- **Railway:** `https://beautystyle-backend-production.up.railway.app`
- **Render:** `https://beautystyle-backend.onrender.com`
- **VPS propio:** Con dominio personalizado

## 🔧 Configuración Avanzada

### Ngrok con URL Fija (Plan Pago)

```bash
# Configurar dominio fijo
ngrok config add-authtoken tu-token
ngrok http 3000 --domain=tu-dominio.ngrok.io
```

### Headers de Ngrok

El backend ya está configurado para aceptar el header `ngrok-skip-browser-warning` que evita la página de advertencia de ngrok.

### Actualizar CORS Dinámicamente

Si necesitas agregar más URLs de ngrok, actualiza `backend/src/main.ts`:

```typescript
const allowedOrigins = [
  'http://localhost:3000',
  'http://localhost:3001',
  'https://bilateral-nosebanded-erma.ngrok-free.app',
  'https://bilateral-nosebanded-erma.ngrok-free.dev',
  // Agrega más URLs aquí
];
```

## 📱 Configuración para Mobile

Si la app móvil necesita conectarse:

1. **Actualizar constante de API:**
   ```dart
   // mobile/lib/core/constants/api_constants.dart
   static const String baseUrl = 'https://bilateral-nosebanded-erma.ngrok-free.dev/v1';
   ```

2. **Rebuild la app:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

## 🧪 Probar Conexión

### Desde el Backoffice:

```bash
# En el navegador, abre la consola y prueba:
fetch('https://bilateral-nosebanded-erma.ngrok-free.dev/v1')
  .then(r => r.json())
  .then(console.log)
```

### Desde Postman/cURL:

```bash
curl https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

## 🔄 Migrar a Producción Permanente

Cuando estés listo para producción:

1. **Desplegar backend en Railway/Render:**
   - Sigue la guía en [DEPLOY_BACKEND.md](./DEPLOY_BACKEND.md)

2. **Actualizar variables de entorno:**
   - Backoffice: Cambiar `NEXT_PUBLIC_API_URL` a la URL permanente
   - Mobile: Actualizar `api_constants.dart`

3. **Actualizar CORS:**
   - Agregar la URL permanente a `ALLOWED_ORIGINS`

## 📚 Recursos

- [Ngrok Documentation](https://ngrok.com/docs)
- [Ngrok Dashboard](https://dashboard.ngrok.com)
- [DEPLOY_BACKEND.md](./DEPLOY_BACKEND.md) - Deploy permanente

## ⚡ Quick Start

```bash
# 1. Iniciar backend
cd backend
npm run start:dev

# 2. En otra terminal, iniciar ngrok
ngrok http 3000

# 3. Copiar la URL de ngrok
# 4. Actualizar backoffice/.env.local con la URL
# 5. Reiniciar backoffice
cd backoffice
npm run dev
```

¡Listo! El backoffice se conectará al backend a través de ngrok.
