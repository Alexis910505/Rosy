# 🔧 Workflow con ngrok - Configuración Actual

## 🎯 Tu Configuración Actual

**Backend:** ✅ Usando ngrok para exponer el servidor local
- Backend corriendo en: `http://localhost:3000`
- ngrok exponiendo en: `https://bilateral-nosebanded-erma.ngrok-free.dev`
- Backend accesible en: `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`

**Backoffice (Web):** ✅ Desplegado en Vercel
- URL: `https://beautystyle.vercel.app` (o similar)
- Conectado al backend vía ngrok

## 📋 Workflows de GitHub Actions

### ✅ Workflow Importante: Deploy Backoffice a Vercel

**Archivo:** `.github/workflows/deploy-backoffice.yml`

**Estado:** ✅ Configurado y funcionando (después de configurar secrets)

**Qué hace:**
- Detecta cambios en `backoffice/**`
- Hace build del proyecto
- Despliega automáticamente a Vercel

**Secrets necesarios:**
- `VERCEL_TOKEN`
- `VERCEL_ORG_ID` = `alexis910505s-projects`
- `VERCEL_PROJECT_ID` = `beautystyle`
- `NEXT_PUBLIC_API_URL` = URL de tu backend (ngrok)

### ⚠️ Workflow Opcional: Deploy Backend

**Archivo:** `.github/workflows/deploy-backend.yml`

**Estado:** ⚠️ No necesario si usas ngrok

**Qué hace:**
- Intenta desplegar a Railway (si secrets configurados)
- Intenta desplegar a Render (si secrets configurados)
- Verifica que el código compile

**Recomendación:**
- Si solo usas ngrok, puedes ignorar este workflow
- Los jobs fallarán si no tienes secrets configurados, pero no afecta el workflow de Vercel
- O puedes desactivarlo si quieres

## 🔄 Flujo de Trabajo Actual

### 1. Desarrollo Local

```bash
# Terminal 1: Backend
cd C:\Proyectos\rosy\backend
npm run start:dev
# Backend corriendo en http://localhost:3000

# Terminal 2: ngrok
C:\Sdk\ngrok.exe http 3000
# ngrok exponiendo en https://bilateral-nosebanded-erma.ngrok-free.dev
```

### 2. Despliegue del Backoffice

**Automático (con GitHub Actions):**
1. Haces cambios en `backoffice/**`
2. Haces push a `main`
3. GitHub Actions detecta el cambio
4. Hace build y despliega a Vercel automáticamente

**Manual (desde Vercel):**
- Vercel también puede detectar los pushes automáticamente
- O puedes hacer deploy manual desde el dashboard de Vercel

### 3. Actualizar URL del Backend en Vercel

**Si cambia la URL de ngrok:**
1. Copia la nueva URL de ngrok
2. Ve a Vercel Dashboard > Settings > Environment Variables
3. Actualiza `NEXT_PUBLIC_API_URL` con la nueva URL
4. Haz redeploy (o espera al siguiente push)

## ✅ Lo Que Necesitas Configurar

### Para Vercel (Backoffice)

**Secrets en GitHub:**
- ✅ `VERCEL_TOKEN` - Token de Vercel
- ✅ `VERCEL_ORG_ID` = `alexis910505s-projects`
- ✅ `VERCEL_PROJECT_ID` = `beautystyle`
- ⚠️ `NEXT_PUBLIC_API_URL` = URL de tu backend (ngrok)

**Variable de Entorno en Vercel:**
- `NEXT_PUBLIC_API_URL` = `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`

### Para Backend (ngrok)

**No necesitas configurar nada en GitHub Actions** porque:
- El backend corre localmente
- ngrok lo expone públicamente
- No necesitas desplegar el backend a producción

## 🎯 Resumen

**Lo importante ahora:**
1. ✅ Configurar secrets de Vercel en GitHub (para deploy automático del backoffice)
2. ✅ Configurar `NEXT_PUBLIC_API_URL` en Vercel (para que apunte a ngrok)
3. ⚠️ El workflow del backend es opcional (puedes ignorarlo si solo usas ngrok)

**Flujo:**
- Backend local → ngrok → Vercel (backoffice) → Usuarios

**No necesitas:**
- ❌ Secrets de Railway
- ❌ Secrets de Render
- ❌ Desplegar el backend a producción (por ahora)

## 📝 Nota

Si en el futuro quieres desplegar el backend a producción (Railway/Render), entonces sí necesitarás configurar esos secrets. Por ahora, con ngrok es suficiente para el demo.
