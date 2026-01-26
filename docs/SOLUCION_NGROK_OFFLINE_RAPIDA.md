# 🚨 Solución Rápida: Ngrok Offline (ERR_NGROK_3200)

## ⚡ Solución en 3 Pasos

### Paso 1: Verificar que el Backend Esté Corriendo

Abre una terminal y verifica:

```powershell
# Verificar que el backend esté corriendo
# Deberías ver algo como:
# 🚀 Server running on http://localhost:3000/v1
```

**Si NO está corriendo:**
```powershell
cd C:\Proyectos\rosy\backend
npm run start:dev
```

Espera a ver: `🚀 Server running on http://localhost:3000/v1`

### Paso 2: Iniciar Ngrok

Abre una **NUEVA terminal** (deja el backend corriendo):

```powershell
ngrok http 3000
```

**Ngrok mostrará:**
```
Forwarding: https://[NUEVA-URL].ngrok-free.dev -> http://localhost:3000
```

**⚠️ IMPORTANTE:** Copia la nueva URL completa (ejemplo: `https://abc123.ngrok-free.dev`)

### Paso 3: Actualizar Vercel (si la URL cambió)

1. **Ve a Vercel Dashboard:**
   - https://vercel.com/dashboard
   - Selecciona tu proyecto

2. **Settings > Environment Variables:**
   - Busca `NEXT_PUBLIC_API_URL`
   - Edita y cambia a: `https://[NUEVA-URL].ngrok-free.dev/v1`
   - **NO olvides agregar `/v1` al final**
   - Selecciona todos los ambientes (Production, Preview, Development)
   - Guarda

3. **Redeploy:**
   - Ve a Deployments
   - Click en los 3 puntos (⋯) del último deployment
   - Selecciona "Redeploy"

## ✅ Verificar que Funciona

1. **Prueba ngrok directamente:**
   ```
   https://[TU-URL-NGROK].ngrok-free.dev/v1
   ```
   Deberías ver: `"BeautyStyle API - Sistema de Reservas para Agencias de Belleza"`

2. **Prueba tu aplicación en Vercel:**
   - Debería funcionar ahora

## 🔍 Verificar Estado

### Backend Corriendo ✅
- Terminal muestra: `🚀 Server running on http://localhost:3000/v1`
- No hay errores en la terminal

### Ngrok Activo ✅
- Terminal muestra: `Session Status: online`
- URL visible: `Forwarding: https://...`

### Vercel Configurado ✅
- Variable `NEXT_PUBLIC_API_URL` tiene la URL correcta
- Deployment reciente

## 🚨 Problemas Comunes

### "Puerto 3000 ya está en uso"
```powershell
# Ver qué está usando el puerto
netstat -ano | findstr :3000

# O cambiar el puerto del backend y actualizar ngrok
ngrok http 3001  # Si cambiaste el puerto
```

### "Ngrok se desconecta frecuentemente"
- Plan gratuito de ngrok tiene límites
- Considera usar un plan de pago para URL fija
- O reinicia ngrok cuando sea necesario

### "La URL de ngrok cambia cada vez"
- Es normal en el plan gratuito
- Actualiza Vercel cada vez que cambie
- O usa un plan de pago para URL fija

## 💡 Consejos

1. **Mantén ambas terminales abiertas:**
   - Terminal 1: Backend (`npm run start:dev`)
   - Terminal 2: Ngrok (`ngrok http 3000`)

2. **NO cierres las terminales** mientras trabajas

3. **Verifica antes del demo:**
   - Backend corriendo ✅
   - Ngrok activo ✅
   - Vercel actualizado ✅

## 📋 Checklist Rápido

- [ ] Backend corriendo en `http://localhost:3000/v1`
- [ ] Ngrok activo con URL visible
- [ ] URL de ngrok copiada
- [ ] `NEXT_PUBLIC_API_URL` actualizada en Vercel (si cambió)
- [ ] Vercel redeployado (si cambió la URL)
- [ ] Probado en el navegador

## 🆘 Si Aún No Funciona

1. **Verifica los logs del backend** - ¿Hay errores?
2. **Verifica los logs de ngrok** - ¿Está conectado?
3. **Prueba la URL directamente** en el navegador
4. **Revisa la configuración de CORS** en el backend
