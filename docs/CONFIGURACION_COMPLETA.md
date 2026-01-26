# ✅ Configuración Completa del Proyecto

## 🎯 Estado Actual

### Backend
- **URL:** `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
- **Estado:** ✅ Configurado y funcionando
- **CORS:** ✅ Configurado para aceptar requests del backoffice

### Backoffice
- **URL Local:** `http://localhost:3001` (o el puerto que uses)
- **Estado:** ✅ Configurado para conectarse al backend
- **Variables:** ✅ `.env.local` configurado

## 📋 Verificación Rápida

### 1. Verificar Backend

```bash
# Probar endpoint
curl https://bilateral-nosebanded-erma.ngrok-free.dev/v1

# O desde el navegador
# Abre: https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

### 2. Verificar Backoffice

```bash
# Iniciar backoffice
cd backoffice
npm run dev

# Abre: http://localhost:3001
# Intenta hacer login
```

### 3. Verificar Conexión

En la consola del navegador (F12):
```javascript
fetch('https://bilateral-nosebanded-erma.ngrok-free.dev/v1')
  .then(r => r.json())
  .then(console.log)
```

## 🔧 Archivos de Configuración

### Backend
- `backend/src/main.ts` - CORS configurado para ngrok
- Variables de entorno en el servidor donde corre

### Backoffice
- `backoffice/.env.local` - URL del backend (local, no se sube a git)
- `backoffice/src/lib/api.ts` - Cliente API configurado

## 🚀 Iniciar Todo

### Terminal 1: Backend
```bash
cd backend
npm run start:dev
# Backend corriendo en http://localhost:3000
```

### Terminal 2: Ngrok (si no está corriendo)
```bash
ngrok http 3000
# Obtendrás una URL como: https://bilateral-nosebanded-erma.ngrok-free.dev
```

### Terminal 3: Backoffice
```bash
cd backoffice
npm run dev
# Backoffice corriendo en http://localhost:3001
```

## 🌐 Desplegar en Internet

### Backend (Permanente)
1. Desplegar en Railway o Render
2. Obtener URL permanente
3. Actualizar `.env.local` del backoffice

### Backoffice
1. Desplegar en Vercel
2. Agregar variable de entorno: `NEXT_PUBLIC_API_URL`
3. Configurar con URL del backend

Ver:
- [DEPLOY_BACKEND.md](./DEPLOY_BACKEND.md)
- [DEPLOY_BACKOFFICE.md](./DEPLOY_BACKOFFICE.md)

## ⚠️ Notas Importantes

1. **Ngrok URLs temporales:**
   - La URL cambia cada vez que reinicias ngrok
   - Para producción, usa Railway/Render

2. **Variables de entorno:**
   - `.env.local` NO se sube a git (correcto)
   - Para producción, configura en Vercel

3. **CORS:**
   - Backend ya configurado para aceptar ngrok
   - Si cambias la URL, actualiza CORS en `backend/src/main.ts`

## 📚 Documentación Relacionada

- [CONFIGURACION_NGROK.md](./CONFIGURACION_NGROK.md) - Guía de ngrok
- [DEPLOY_BACKEND.md](./DEPLOY_BACKEND.md) - Deploy permanente del backend
- [DEPLOY_BACKOFFICE.md](./DEPLOY_BACKOFFICE.md) - Deploy del backoffice
- [backoffice/README_DEPLOY.md](../backoffice/README_DEPLOY.md) - Configuración del backoffice

## ✅ Checklist

- [x] Backend configurado con ngrok
- [x] CORS configurado en backend
- [x] Backoffice configurado con `.env.local`
- [x] Variables de entorno correctas
- [ ] Backend desplegado permanentemente (opcional)
- [ ] Backoffice desplegado en Vercel (opcional)
