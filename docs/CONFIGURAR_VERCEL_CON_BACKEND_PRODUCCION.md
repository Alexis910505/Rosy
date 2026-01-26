# 🔗 Configurar Vercel con Backend de Producción

## 🎯 Objetivo

Actualizar Vercel para que use el backend de producción (Railway) en lugar de ngrok.

## 📋 Pasos

### Paso 1: Obtener URL del Backend de Producción

Primero necesitas la URL de tu backend desplegado en Railway (o Render):

Ejemplo:
```
https://beautystyle-backend-production.up.railway.app
```

### Paso 2: Ir a Variables de Entorno en Vercel

1. Ve a tu proyecto en Vercel: https://vercel.com/dashboard
2. Selecciona tu proyecto `beautystyle-backoffice`
3. Click en **"Settings"** (⚙️)
4. Click en **"Environment Variables"** en el menú lateral

### Paso 3: Actualizar NEXT_PUBLIC_API_URL

1. Busca la variable `NEXT_PUBLIC_API_URL`
2. Si existe, click en los **3 puntos** (⋯) y selecciona **"Edit"**
3. Si no existe, click en **"Add New"**

4. Configura:
   - **Key (Nombre):** `NEXT_PUBLIC_API_URL`
   - **Value (Valor):** `https://beautystyle-backend-production.up.railway.app/v1`
     - ⚠️ **IMPORTANTE:** Agrega `/v1` al final de la URL
   - **Environments:** Selecciona todas:
     - ✅ Production
     - ✅ Preview
     - ✅ Development

5. Click en **"Save"** o **"Add"**

### Paso 4: Redeploy en Vercel

1. Ve a **"Deployments"**
2. Click en los **3 puntos** (⋯) del último deployment
3. Selecciona **"Redeploy"**
4. **Desactiva** "Use existing Build Cache" (opcional, pero recomendado)
5. Click en **"Redeploy"**
6. Espera 2-3 minutos

### Paso 5: Verificar

1. Después del redeploy, abre tu aplicación en Vercel
2. Intenta hacer login o cualquier acción que requiera el backend
3. Debería conectarse al backend de producción

## 🔍 Verificar en el Navegador

1. Abre tu aplicación en Vercel
2. Abre las **DevTools** (F12)
3. Ve a la pestaña **"Network"**
4. Intenta hacer login o cualquier acción
5. Deberías ver requests a:
   ```
   https://beautystyle-backend-production.up.railway.app/v1/...
   ```

## ⚠️ Si el Backend Aún No Está Desplegado

Si aún no has desplegado el backend en producción:

1. **Sigue la guía:** [DEPLOY_BACKEND_PRODUCCION.md](./DEPLOY_BACKEND_PRODUCCION.md)
2. **Despliega el backend** en Railway o Render
3. **Obtén la URL** del backend
4. **Vuelve aquí** y actualiza la variable de entorno

## 📋 Resumen

```
Antes (ngrok - desarrollo):
NEXT_PUBLIC_API_URL = https://bilateral-nosebanded-erma.ngrok-free.dev/v1

Después (Railway - producción):
NEXT_PUBLIC_API_URL = https://beautystyle-backend-production.up.railway.app/v1
```

## ✅ Checklist

- [ ] Backend desplegado en Railway/Render
- [ ] URL del backend obtenida
- [ ] Variable `NEXT_PUBLIC_API_URL` actualizada en Vercel
- [ ] Agregado `/v1` al final de la URL
- [ ] Seleccionados todos los ambientes (Production, Preview, Development)
- [ ] Vercel redeployado
- [ ] Verificado que funciona desde el navegador

## 🎉 ¡Listo!

Después de estos pasos:
- ✅ Vercel usará el backend de producción
- ✅ No dependerás de ngrok
- ✅ Todo funcionará desde internet
- ✅ La app móvil también podrá acceder
