# 🚀 Desplegar Backend en Producción - Guía Completa

## 🎯 Objetivo

Desplegar el backend en producción para que:
- ✅ La web en Vercel pueda acceder
- ✅ La app móvil pueda acceder
- ✅ Todo funcione desde internet

## 📋 Opción Recomendada: Railway

**Railway** es la opción más fácil y recomendada porque:
- ✅ PostgreSQL incluido automáticamente
- ✅ Deploy automático desde GitHub
- ✅ HTTPS/SSL automático
- ✅ Plan gratuito generoso
- ✅ Muy fácil de configurar

## 🚀 Pasos para Desplegar en Railway

### Paso 1: Crear Cuenta en Railway

1. Ve a: **https://railway.app**
2. Click en **"Start a New Project"** o **"Login"**
3. Selecciona **"Login with GitHub"**
4. Autoriza a Railway a acceder a tus repositorios

### Paso 2: Crear Nuevo Proyecto

1. En el dashboard de Railway, click en **"New Project"**
2. Selecciona **"Deploy from GitHub repo"**
3. Busca y selecciona: **`beautystyle`** (tu repositorio)
4. Railway detectará automáticamente que es un proyecto Node.js

### Paso 3: Configurar el Servicio

1. Railway creará un servicio automáticamente
2. Click en el servicio para configurarlo
3. Ve a **"Settings"**
4. Configura:
   - **Root Directory:** `backend` ⚠️ (IMPORTANTE)
   - **Build Command:** `npm run build` (ya está en railway.json)
   - **Start Command:** `npm run start:prod` (ya está en railway.json)

### Paso 4: Agregar Base de Datos PostgreSQL

1. En el proyecto, click en **"New"** (botón verde)
2. Selecciona **"Database"** > **"Add PostgreSQL"**
3. Railway creará automáticamente una base de datos PostgreSQL
4. Se llamará algo como: `Postgres`

### Paso 5: Configurar Variables de Entorno

1. Ve al servicio del backend (no a la base de datos)
2. Click en **"Variables"**
3. Agrega las siguientes variables:

```env
# Aplicación
NODE_ENV=production
PORT=3000

# Base de Datos (Railway usa referencias especiales)
DB_HOST=${{Postgres.PGHOST}}
DB_PORT=${{Postgres.PGPORT}}
DB_USERNAME=${{Postgres.PGUSER}}
DB_PASSWORD=${{Postgres.PGPASSWORD}}
DB_DATABASE=${{Postgres.PGDATABASE}}

# JWT (GENERA UNO SEGURO)
JWT_SECRET=tu-secret-key-super-segura-minimo-32-caracteres-aqui
JWT_EXPIRES_IN=7d

# CORS (agrega tu URL de Vercel después del deploy)
ALLOWED_ORIGINS=https://beautystyle-backoffice.vercel.app,https://*.vercel.app,https://*.vercel.dev
```

**⚠️ IMPORTANTE:**
- `${{Postgres.VARIABLE}}` es la sintaxis de Railway para referenciar la base de datos
- Reemplaza `Postgres` con el nombre exacto de tu servicio de base de datos
- Genera un `JWT_SECRET` seguro (mínimo 32 caracteres)

### Paso 6: Generar JWT_SECRET Seguro

Puedes generar uno con:
```bash
# En PowerShell
-join ((65..90) + (97..122) + (48..57) | Get-Random -Count 32 | ForEach-Object {[char]$_})

# O usa un generador online: https://randomkeygen.com/
```

### Paso 7: Deploy

1. Railway desplegará automáticamente cuando detecte cambios
2. O puedes hacer click en **"Deploy"** manualmente
3. Espera 2-5 minutos mientras Railway:
   - Instala dependencias
   - Compila el proyecto
   - Inicia el servidor

### Paso 8: Obtener la URL del Backend

1. Después del deploy, ve a **"Settings"** del servicio
2. Busca **"Domains"** o **"Public Domain"**
3. Railway generará una URL como:
   ```
   https://beautystyle-backend-production.up.railway.app
   ```
4. **Copia esta URL** - la necesitarás para configurar Vercel

### Paso 9: Ejecutar Migraciones

Después del primer deploy, necesitas ejecutar las migraciones:

1. Ve a **"Deployments"** en Railway
2. Click en el último deployment
3. Click en **"View Logs"**
4. O usa Railway CLI:
   ```bash
   npm install -g @railway/cli
   railway login
   railway link
   railway run npm run migration:run
   ```

O ejecuta manualmente desde la base de datos:
- Ve a la base de datos en Railway
- Click en **"Query"** o **"Connect"**
- Ejecuta los archivos SQL de `backend/migrations/`

### Paso 10: Crear Super Admin

```bash
railway run npm run create-super-admin
```

O desde Railway Dashboard:
- Ve a **"Deployments"** > **"Shell"**
- Ejecuta: `npm run create-super-admin`

## 🔗 Configurar Vercel para Usar el Backend de Producción

### Paso 1: Obtener URL del Backend

Ya tienes la URL de Railway (ejemplo):
```
https://beautystyle-backend-production.up.railway.app
```

### Paso 2: Actualizar Variable de Entorno en Vercel

1. Ve a tu proyecto en Vercel
2. Click en **"Settings"** > **"Environment Variables"**
3. Busca `NEXT_PUBLIC_API_URL`
4. **Edita** y cambia el valor a:
   ```
   https://beautystyle-backend-production.up.railway.app/v1
   ```
   (Agrega `/v1` al final)
5. Selecciona todos los ambientes:
   - ✅ Production
   - ✅ Preview
   - ✅ Development
6. Click en **"Save"**

### Paso 3: Redeploy en Vercel

1. Ve a **"Deployments"**
2. Click en los **3 puntos** (⋯) del último deployment
3. Selecciona **"Redeploy"**
4. Espera a que termine

## ✅ Verificar que Todo Funciona

### 1. Probar el Backend

Abre en tu navegador:
```
https://beautystyle-backend-production.up.railway.app/v1
```

Deberías ver:
```
"BeautyStyle API - Sistema de Reservas para Agencias de Belleza"
```

### 2. Probar Health Check

```
https://beautystyle-backend-production.up.railway.app/v1/health
```

Deberías ver:
```json
{
  "status": "ok",
  "timestamp": "..."
}
```

### 3. Probar desde Vercel

1. Abre tu aplicación en Vercel
2. Intenta hacer login
3. Debería conectarse al backend de Railway

## 🔄 Actualizar CORS en el Backend

Después de obtener la URL de Vercel, actualiza `ALLOWED_ORIGINS` en Railway:

1. Ve a Railway > Variables
2. Edita `ALLOWED_ORIGINS`:
   ```
   https://beautystyle-backoffice.vercel.app,https://*.vercel.app,https://*.vercel.dev
   ```
3. Railway redeployará automáticamente

## 📱 Configurar App Móvil

En tu app móvil Flutter, actualiza la URL del backend:

```dart
// En tu archivo de configuración
const String API_BASE_URL = 'https://beautystyle-backend-production.up.railway.app/v1';
```

## 🎯 Resumen del Flujo

```
┌─────────────────┐
│   Vercel (Web)  │
│  Frontend Next.js│
└────────┬────────┘
         │
         │ HTTPS Request
         │
         ▼
┌─────────────────┐
│  Railway (API)   │
│  Backend NestJS  │
└────────┬────────┘
         │
         │ PostgreSQL Connection
         │
         ▼
┌─────────────────┐
│  Railway (DB)    │
│  PostgreSQL      │
└─────────────────┘
```

## 🆘 Solución de Problemas

### Error: "Cannot connect to database"

**Solución:**
- Verifica que las variables `${{Postgres.*}}` estén correctas
- Verifica que el servicio de base de datos esté corriendo
- Revisa los logs en Railway

### Error: "CORS policy"

**Solución:**
- Agrega la URL de Vercel a `ALLOWED_ORIGINS`
- Verifica que el formato sea correcto (sin espacios)

### Error: "JWT_SECRET not defined"

**Solución:**
- Agrega `JWT_SECRET` en las variables de entorno
- Usa un secret seguro (mínimo 32 caracteres)

### El backend no responde

**Solución:**
- Verifica los logs en Railway
- Verifica que el puerto sea 3000
- Verifica que `NODE_ENV=production`

## 📚 Más Información

- [DEPLOY_BACKEND.md](./DEPLOY_BACKEND.md) - Guía completa de deployment
- [Railway Documentation](https://docs.railway.app)
- [NestJS Deployment](https://docs.nestjs.com/recipes/deployment)

## ✅ Checklist Final

- [ ] Backend desplegado en Railway
- [ ] Base de datos PostgreSQL creada
- [ ] Variables de entorno configuradas
- [ ] Migraciones ejecutadas
- [ ] Super admin creado
- [ ] URL del backend obtenida
- [ ] Variable `NEXT_PUBLIC_API_URL` actualizada en Vercel
- [ ] Vercel redeployado
- [ ] Backend accesible desde internet
- [ ] Web en Vercel conectada al backend
- [ ] CORS configurado correctamente

## 🎉 ¡Listo!

Después de completar estos pasos:
- ✅ Backend en producción (Railway)
- ✅ Web en producción (Vercel)
- ✅ Base de datos en producción (Railway PostgreSQL)
- ✅ Todo conectado y funcionando

¡Tu aplicación está completamente desplegada en producción! 🚀
