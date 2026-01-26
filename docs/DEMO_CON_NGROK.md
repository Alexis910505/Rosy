# 🎬 Demo con Ngrok - Guía Rápida

## 🎯 Objetivo

Mostrar un demo funcional usando ngrok para exponer el backend localmente.

## ✅ Configuración Actual

Tu setup actual es perfecto para un demo:
- ✅ Backend local con ngrok
- ✅ Web desplegada en Vercel
- ✅ Todo conectado

## 🚀 Pasos para el Demo

### Paso 1: Iniciar el Backend Local

```bash
cd backend
npm run start:dev
```

Deberías ver:
```
🚀 Server running on http://localhost:3000/v1
```

### Paso 2: Iniciar Ngrok

En otra terminal:

```bash
ngrok http 3000
```

Ngrok mostrará algo como:
```
Forwarding: https://bilateral-nosebanded-erma.ngrok-free.dev -> http://localhost:3000
```

**⚠️ IMPORTANTE:** Copia la URL de ngrok (la que empieza con `https://`)

### Paso 3: Verificar que Vercel Tiene la URL Correcta

1. Ve a Vercel: https://vercel.com/dashboard
2. Selecciona tu proyecto
3. Settings > Environment Variables
4. Verifica que `NEXT_PUBLIC_API_URL` sea:
   ```
   https://bilateral-nosebanded-erma.ngrok-free.dev/v1
   ```
   (O la URL actual de ngrok)

5. Si cambió, actualízala y haz redeploy

### Paso 4: Verificar que Funciona

1. Abre tu aplicación en Vercel
2. Abre DevTools (F12) > Network
3. Intenta hacer login o cualquier acción
4. Deberías ver requests a tu URL de ngrok

## ⚠️ Importante para el Demo

### 1. Mantener Ngrok Activo

- ✅ **NO cierres** la terminal de ngrok durante el demo
- ✅ **NO apagues** tu computadora
- ✅ Mantén el backend corriendo

### 2. Si la URL de Ngrok Cambia

Si reinicias ngrok y obtienes una nueva URL:

1. **Actualiza en Vercel:**
   - Settings > Environment Variables
   - Edita `NEXT_PUBLIC_API_URL` con la nueva URL
   - Redeploy

2. **O usa ngrok con URL fija (plan pago):**
   ```bash
   ngrok http 3000 --domain=tu-dominio.ngrok.io
   ```

### 3. Plan Gratuito de Ngrok

- ✅ Funciona perfecto para demos
- ⚠️ URL cambia si reinicias ngrok
- ⚠️ Límite de conexiones (suficiente para demo)

## 🎬 Checklist para el Demo

- [ ] Backend corriendo localmente (`npm run start:dev`)
- [ ] Ngrok activo y mostrando la URL
- [ ] URL de ngrok configurada en Vercel
- [ ] Vercel desplegado y funcionando
- [ ] Probado que la web se conecta al backend
- [ ] Datos de prueba en la base de datos (si es necesario)

## 🔧 Solución de Problemas Rápidos

### Error: "Cannot connect to API"

**Solución:**
1. Verifica que ngrok esté corriendo
2. Verifica que el backend esté corriendo
3. Verifica la URL en Vercel

### Error: "CORS policy"

**Solución:**
- El backend ya está configurado para aceptar ngrok
- Verifica que la URL de ngrok esté en `ALLOWED_ORIGINS` (ya está)

### La URL de Ngrok Cambió

**Solución:**
1. Copia la nueva URL de ngrok
2. Actualiza en Vercel
3. Redeploy

## 📱 Para Mostrar el Demo

### Opción 1: Solo Web
- Abre la URL de Vercel en el navegador
- Muestra las funcionalidades
- Todo debería funcionar si ngrok está activo

### Opción 2: Web + Móvil
- Web: URL de Vercel
- Móvil: Actualiza la URL del backend en el código Flutter
- Rebuild la app

## 💡 Consejos para el Demo

1. **Prepara datos de prueba:**
   - Crea usuarios de ejemplo
   - Crea servicios de ejemplo
   - Crea citas de ejemplo

2. **Ten un backup:**
   - Si algo falla, puedes reiniciar rápidamente
   - Ten la URL de ngrok anotada

3. **Prueba antes:**
   - Verifica que todo funcione antes del demo
   - Prueba en diferentes navegadores

4. **Explica el setup:**
   - Puedes mencionar que es un demo con backend local
   - Menciona que en producción estará desplegado

## 🎯 Después del Demo

Cuando estés listo para producción:
- Sigue la guía: [DEPLOY_BACKEND_PRODUCCION.md](./DEPLOY_BACKEND_PRODUCCION.md)
- Despliega en Railway
- Actualiza Vercel con la URL permanente

## ✅ Resumen Rápido

Para el demo:
1. ✅ Backend local corriendo
2. ✅ Ngrok activo
3. ✅ Vercel configurado con URL de ngrok
4. ✅ Todo funcionando

**¡Listo para mostrar el demo!** 🎬
