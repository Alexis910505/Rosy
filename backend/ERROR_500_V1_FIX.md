# 🔧 Solución: Error 500 en `/v1`

## 🔴 Problema

Error al acceder a `GET /v1`:
```json
{
  "statusCode": 500,
  "timestamp": "2026-01-26T20:48:17.278Z",
  "path": "/v1",
  "error": "Internal server error"
}
```

## ✅ Solución Aplicada

### 1. Agregar `@Public()` al AppController

El `JwtAuthGuard` está configurado globalmente, lo que significa que todas las rutas requieren autenticación por defecto. La ruta `/v1` necesita ser pública.

**Cambio realizado:**
- Agregado `@Public()` al método `getHello()` en `AppController`
- Agregado `@Public()` al método `health()` en `AppController`

### 2. Actualizar CORS para Vercel

El backend ahora permite requests desde todas las URLs de Vercel:
- `https://*.vercel.app`
- `https://*.vercel.dev`

## 🔍 Verificar que Funciona

### Paso 1: Reiniciar el Backend

Si el backend está corriendo localmente:
```bash
cd backend
npm run start:dev
```

O si está en producción, hacer un redeploy.

### Paso 2: Probar la Ruta

Hacer una petición a:
```
GET https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

Deberías recibir:
```json
"BeautyStyle API - Sistema de Reservas para Agencias de Belleza"
```

### Paso 3: Probar Health Check

```
GET https://bilateral-nosebanded-erma.ngrok-free.dev/v1/health
```

Deberías recibir:
```json
{
  "status": "ok",
  "timestamp": "2026-01-26T20:48:17.278Z"
}
```

## 📋 Cambios Realizados

1. ✅ `backend/src/app.controller.ts`:
   - Agregado `@Public()` a `getHello()`
   - Agregado `@Public()` a `health()`

2. ✅ `backend/src/main.ts`:
   - Actualizado CORS para permitir URLs de Vercel
   - Agregado soporte para regex en allowedOrigins

## ⚠️ Si el Error Persiste

### Verificar Logs del Backend

1. Revisar los logs del backend para ver el error específico
2. Verificar que la base de datos esté conectada
3. Verificar que las variables de entorno estén configuradas

### Posibles Causas Adicionales

1. **Error de conexión a la base de datos:**
   - Verificar `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD`, `DB_DATABASE`
   - Verificar que la base de datos esté accesible

2. **Error en JWT_SECRET:**
   - Verificar que `JWT_SECRET` esté configurado
   - Aunque con `@Public()` esto no debería afectar

3. **Error en el AppService:**
   - El método `getHello()` es simple, pero verificar que no haya problemas

## 📚 Más Información

- [DEPLOY_BACKEND.md](../docs/DEPLOY_BACKEND.md) - Guía de deployment del backend
- [CONFIGURACION_NGROK.md](../docs/CONFIGURACION_NGROK.md) - Configuración de ngrok
