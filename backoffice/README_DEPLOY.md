# 🚀 Configuración de Deploy - Backoffice

## ✅ Configuración Actual

El backoffice está configurado para conectarse al backend en:
```
https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

## 📋 Variables de Entorno

### Desarrollo Local

El archivo `.env.local` está configurado con:
```env
NEXT_PUBLIC_API_URL=https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

### Producción (Vercel)

Si desplegas en Vercel, agrega esta variable de entorno:

1. Ve a tu proyecto en Vercel
2. Settings > Environment Variables
3. Agrega:
   - **Key:** `NEXT_PUBLIC_API_URL`
   - **Value:** `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
   - **Environment:** Production, Preview, Development
4. Guarda y redeploy

## 🔄 Actualizar URL del Backend

Si cambias la URL del backend (por ejemplo, cuando migres a Railway):

### Desarrollo Local:
1. Edita `backoffice/.env.local`
2. Actualiza `NEXT_PUBLIC_API_URL`
3. Reinicia el servidor: `npm run dev`

### Producción (Vercel):
1. Ve a Settings > Environment Variables
2. Edita `NEXT_PUBLIC_API_URL`
3. Guarda (se redeployará automáticamente)

## 🧪 Verificar Configuración

### Probar Conexión:

```bash
# Desde el navegador (consola del navegador)
fetch('https://bilateral-nosebanded-erma.ngrok-free.dev/v1')
  .then(r => r.json())
  .then(console.log)
  .catch(console.error)
```

### Verificar Variable de Entorno:

El backoffice usa la variable en `src/lib/api.ts`:
```typescript
baseURL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000/v1'
```

## ⚠️ Nota sobre Ngrok

- La URL de ngrok cambia cada vez que reinicias ngrok (plan gratuito)
- Para producción permanente, considera desplegar el backend en Railway o Render
- Ver [DEPLOY_BACKEND.md](../docs/DEPLOY_BACKEND.md) para deploy permanente

## 📚 Más Información

- [CONFIGURACION_NGROK.md](../docs/CONFIGURACION_NGROK.md) - Guía completa de ngrok
- [DEPLOY_BACKOFFICE.md](../docs/DEPLOY_BACKOFFICE.md) - Deploy del backoffice
- [DEPLOY_BACKEND.md](../docs/DEPLOY_BACKEND.md) - Deploy permanente del backend
