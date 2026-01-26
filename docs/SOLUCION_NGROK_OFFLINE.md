# 🔧 Solución: Ngrok Offline (ERR_NGROK_3200)

## 🔴 Error

```
ERR_NGROK_3200
The endpoint bilateral-nosebanded-erma.ngrok-free.dev is offline.
```

**Significado:** Ngrok no está corriendo o se desconectó.

## ✅ Solución Rápida

### Paso 1: Verificar que el Backend Esté Corriendo

```bash
cd backend
npm run start:dev
```

Deberías ver:
```
🚀 Server running on http://localhost:3000/v1
```

**Si no está corriendo:** Inícialo primero.

### Paso 2: Iniciar Ngrok

En una **nueva terminal** (deja el backend corriendo):

```bash
ngrok http 3000
```

Ngrok mostrará algo como:
```
Forwarding: https://[nueva-url].ngrok-free.dev -> http://localhost:3000
```

**⚠️ IMPORTANTE:** La URL puede cambiar. Copia la nueva URL.

### Paso 3: Actualizar Vercel con la Nueva URL

Si la URL de ngrok cambió:

1. **Ve a Vercel:**
   - https://vercel.com/dashboard
   - Selecciona tu proyecto

2. **Settings > Environment Variables:**
   - Busca `NEXT_PUBLIC_API_URL`
   - Edita y cambia a la nueva URL de ngrok
   - **Agrega `/v1` al final:**
     ```
     https://[nueva-url].ngrok-free.dev/v1
     ```
   - Selecciona todos los ambientes (Production, Preview, Development)
   - Guarda

3. **Redeploy:**
   - Ve a Deployments
   - Click en los 3 puntos (⋯) del último deployment
   - Selecciona "Redeploy"

### Paso 4: Verificar

1. Abre tu aplicación en Vercel
2. Debería funcionar ahora

## 🔍 Verificar que Ngrok Está Activo

### Opción 1: Desde la Terminal

Si ngrok está corriendo, verás en la terminal:
```
Session Status: online
Forwarding: https://[url].ngrok-free.dev -> http://localhost:3000
```

### Opción 2: Desde el Navegador

Abre en el navegador:
```
https://[tu-url-ngrok].ngrok-free.dev/v1
```

Deberías ver:
```
"BeautyStyle API - Sistema de Reservas para Agencias de Belleza"
```

Si ves el error `ERR_NGROK_3200`, ngrok NO está corriendo.

## 🚨 Problemas Comunes

### Problema 1: Ngrok se Desconectó

**Solución:**
- Reinicia ngrok: `ngrok http 3000`
- Actualiza la URL en Vercel si cambió

### Problema 2: El Backend No Está Corriendo

**Solución:**
```bash
cd backend
npm run start:dev
```

Espera a que veas: `🚀 Server running on http://localhost:3000/v1`

### Problema 3: Puerto 3000 Ocupado

**Solución:**
- Verifica que no haya otro proceso usando el puerto 3000
- O cambia el puerto en el backend y actualiza ngrok:
  ```bash
  ngrok http 3001  # Si cambiaste el puerto
  ```

### Problema 4: URL de Ngrok Cambió

**Solución:**
- Es normal en el plan gratuito
- Copia la nueva URL
- Actualiza en Vercel
- Redeploy

## 💡 Consejos para Evitar el Problema

### 1. Mantener Ngrok Activo

- ✅ **NO cierres** la terminal de ngrok
- ✅ **NO apagues** tu computadora
- ✅ Mantén ambas terminales abiertas:
  - Terminal 1: Backend (`npm run start:dev`)
  - Terminal 2: Ngrok (`ngrok http 3000`)

### 2. Usar Ngrok con URL Fija (Opcional)

Si tienes plan de pago de ngrok:
```bash
ngrok http 3000 --domain=tu-dominio.ngrok.io
```

Esto evita que la URL cambie.

### 3. Verificar Antes del Demo

Antes de mostrar el demo:
1. Verifica que el backend esté corriendo
2. Verifica que ngrok esté activo
3. Prueba la URL en el navegador
4. Verifica que Vercel tenga la URL correcta

## 📋 Checklist de Verificación

- [ ] Backend corriendo (`npm run start:dev`)
- [ ] Ngrok activo (`ngrok http 3000`)
- [ ] URL de ngrok copiada
- [ ] URL actualizada en Vercel (si cambió)
- [ ] Vercel redeployado (si cambió la URL)
- [ ] Probado en el navegador

## 🎯 Resumen Rápido

1. **Inicia el backend:** `cd backend && npm run start:dev`
2. **Inicia ngrok:** `ngrok http 3000` (en otra terminal)
3. **Copia la URL** de ngrok
4. **Actualiza en Vercel** si cambió
5. **Redeploy Vercel** si cambió la URL
6. **Prueba** que funciona

## 🆘 Si Aún No Funciona

1. **Verifica los logs del backend** - ¿Hay errores?
2. **Verifica los logs de ngrok** - ¿Está conectado?
3. **Prueba la URL directamente** en el navegador
4. **Revisa la configuración de CORS** en el backend

## 📚 Más Información

- [DEMO_CON_NGROK.md](./DEMO_CON_NGROK.md) - Guía completa del demo
- [CONFIGURACION_NGROK.md](./CONFIGURACION_NGROK.md) - Configuración de ngrok
