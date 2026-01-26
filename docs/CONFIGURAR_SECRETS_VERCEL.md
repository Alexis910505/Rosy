# 🔑 Configurar Secrets de Vercel en GitHub

## 🎯 Objetivo

Configurar los secrets necesarios en GitHub para que el workflow de GitHub Actions pueda desplegar automáticamente a Vercel.

## 📋 Secrets Requeridos

Necesitas configurar estos 3 secrets en GitHub:

1. **`VERCEL_TOKEN`** - Token de autenticación de Vercel
2. **`VERCEL_ORG_ID`** - ID de tu organización/equipo en Vercel
3. **`VERCEL_PROJECT_ID`** - ID del proyecto en Vercel

**Opcional pero recomendado:**
4. **`NEXT_PUBLIC_API_URL`** - URL del backend API

## 🔧 Paso 1: Obtener VERCEL_TOKEN

### Opción A: Desde Vercel Dashboard (Recomendado)

1. Ve a: **https://vercel.com/account/tokens**
2. Si no estás logueado, inicia sesión
3. Click en **"Create Token"**
4. Dale un nombre descriptivo: `GitHub Actions - beautystyle`
5. Selecciona el scope: **"Full Account"** (o el que necesites)
6. Click en **"Create Token"**
7. ⚠️ **IMPORTANTE:** Copia el token inmediatamente, solo se muestra una vez
8. Guárdalo en un lugar seguro (no lo compartas)

### Opción B: Desde Vercel CLI

```bash
# Instalar Vercel CLI
npm i -g vercel

# Login
vercel login

# Ver información (incluye token)
vercel whoami
```

## 🔧 Paso 2: Obtener VERCEL_ORG_ID

### Opción A: Desde la URL de Vercel

1. Ve a tu proyecto en Vercel: **https://vercel.com/[tu-usuario]/[nombre-proyecto]**
2. Mira la URL, verás algo como: `https://vercel.com/alexis910505/beautystyle-backoffice`
3. El `ORG_ID` es la parte después de `/` y antes del nombre del proyecto
4. En este ejemplo: `alexis910505` sería el `ORG_ID`

**O también:**
- Ve a: **https://vercel.com/[tu-usuario]/settings**
- El `ORG_ID` es tu username o el nombre de tu equipo

### Opción B: Desde Vercel CLI

```bash
cd backoffice
vercel link
# Te mostrará el Org ID
```

## 🔧 Paso 3: Obtener VERCEL_PROJECT_ID

### Opción A: Desde Vercel Dashboard

1. Ve a tu proyecto en Vercel: **https://vercel.com/[tu-usuario]/[nombre-proyecto]**
2. Ve a **Settings** > **General**
3. Busca **"Project ID"** o **"Project Name"**
4. El Project ID puede ser:
   - El nombre del proyecto (ej: `beautystyle-backoffice`)
   - O un ID único (ej: `prj_xxxxxxxxxxxxx`)

### Opción B: Desde Vercel CLI

```bash
cd backoffice
vercel link
# Te mostrará el Project ID
```

### Opción C: Desde el archivo .vercel

Si ya tienes el proyecto vinculado localmente:

```bash
cd backoffice
cat .vercel/project.json
# Verás algo como:
# {
#   "orgId": "tu-org-id",
#   "projectId": "tu-project-id"
# }
```

## 🔧 Paso 4: Obtener NEXT_PUBLIC_API_URL (Opcional)

Esta es la URL de tu backend en producción:

- Si usas ngrok: `https://tu-url.ngrok-free.dev/v1`
- Si usas Railway: `https://tu-proyecto.railway.app/v1`
- Si usas Render: `https://tu-proyecto.onrender.com/v1`

**Ejemplo:**
```
https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

## ✅ Paso 5: Agregar Secrets en GitHub

1. Ve a: **https://github.com/Alexis910505/beautystyle/settings/secrets/actions**

2. Click en **"New repository secret"**

3. Agrega cada secret uno por uno:

   **Secret 1: VERCEL_TOKEN**
   - **Name:** `VERCEL_TOKEN`
   - **Secret:** (pega el token que copiaste)
   - Click en **"Add secret"**

   **Secret 2: VERCEL_ORG_ID**
   - **Name:** `VERCEL_ORG_ID`
   - **Secret:** `alexis910505s-projects`
   - Click en **"Add secret"**

   **Secret 3: VERCEL_PROJECT_ID**
   - **Name:** `VERCEL_PROJECT_ID`
   - **Secret:** `beautystyle` (o el ID único si lo ves en Settings)
   - Click en **"Add secret"**

   **Secret 4: NEXT_PUBLIC_API_URL (Opcional)**
   - **Name:** `NEXT_PUBLIC_API_URL`
   - **Secret:** (URL de tu backend, ej: `https://tu-backend.railway.app/v1`)
   - Click en **"Add secret"**

4. Verifica que todos los secrets estén listados

## 🧪 Paso 6: Probar el Workflow

### Opción A: Trigger Manual

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
2. Selecciona **"Deploy Backoffice to Vercel"**
3. Click en **"Run workflow"** (botón arriba a la derecha)
4. Selecciona la rama **`main`**
5. Click en **"Run workflow"**
6. Espera a que se ejecute
7. Verifica que el job **"deploy"** se ejecute (no solo "build-only")

### Opción B: Push de Prueba

1. Haz un pequeño cambio en `backoffice/` (ej: un comentario en un archivo)
2. Haz commit y push:
   ```bash
   cd C:\Proyectos\rosy
   git add backoffice/
   git commit -m "test: trigger vercel deployment"
   git push origin main
   ```
3. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
4. Verifica que el workflow se ejecute automáticamente

## ✅ Verificar que Funciona

### En GitHub Actions

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
2. Busca el workflow **"Deploy Backoffice to Vercel"**
3. Click en la ejecución más reciente
4. Verifica que:
   - ✅ El job **"deploy"** se ejecute (no solo "build-only")
   - ✅ Todos los steps sean exitosos (verde)
   - ✅ El step **"Deploy to Vercel"** complete sin errores

### En Vercel

1. Ve a tu proyecto en Vercel
2. Ve a la pestaña **"Deployments"**
3. Deberías ver un nuevo deployment creado por GitHub Actions
4. Verifica que el deployment esté en estado **"Ready"**

## 🆘 Problemas Comunes

### Problema 1: "Workflow ejecuta pero solo build-only"

**Causa:** Los secrets no están configurados o están vacíos

**Solución:**
- Verifica que los secrets estén en: https://github.com/Alexis910505/beautystyle/settings/secrets/actions
- Verifica que los nombres sean exactos: `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`
- Verifica que los valores no estén vacíos

### Problema 2: "Deploy to Vercel falla con error de autenticación"

**Causa:** `VERCEL_TOKEN` es inválido o expiró

**Solución:**
- Genera un nuevo token en: https://vercel.com/account/tokens
- Actualiza el secret `VERCEL_TOKEN` en GitHub

### Problema 3: "Deploy to Vercel falla con error de proyecto no encontrado"

**Causa:** `VERCEL_PROJECT_ID` o `VERCEL_ORG_ID` son incorrectos

**Solución:**
- Verifica el Project ID en Vercel Dashboard > Settings > General
- Verifica el Org ID en la URL de Vercel o en Settings
- Actualiza los secrets en GitHub

### Problema 4: "Workflow no se ejecuta automáticamente"

**Causa:** Los cambios no son en `backoffice/**` o no estás en la rama `main`

**Solución:**
- Verifica que estés haciendo push a `main`
- Verifica que los cambios sean en archivos dentro de `backoffice/`
- O haz trigger manual del workflow

## 📋 Checklist Final

- [ ] `VERCEL_TOKEN` configurado en GitHub
- [ ] `VERCEL_ORG_ID` configurado en GitHub
- [ ] `VERCEL_PROJECT_ID` configurado en GitHub
- [ ] `NEXT_PUBLIC_API_URL` configurado (opcional pero recomendado)
- [ ] Workflow se ejecuta automáticamente en push a `main`
- [ ] Job "deploy" se ejecuta (no solo "build-only")
- [ ] Deployment aparece en Vercel
- [ ] La aplicación funciona en producción

## 🎯 Resumen

**Pasos principales:**
1. ✅ Obtener `VERCEL_TOKEN` desde Vercel Dashboard
2. ✅ Obtener `VERCEL_ORG_ID` desde la URL o Settings
3. ✅ Obtener `VERCEL_PROJECT_ID` desde Settings o CLI
4. ✅ Agregar los 3 secrets en GitHub
5. ✅ Probar el workflow (trigger manual o push)

**Una vez configurado:**
- ✅ Cada push a `main` con cambios en `backoffice/**` desplegará automáticamente
- ✅ No necesitarás desplegar manualmente desde Vercel
- ✅ GitHub Actions manejará todo el proceso
