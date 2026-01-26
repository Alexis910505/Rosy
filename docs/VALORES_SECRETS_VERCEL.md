# 🔑 Valores de Secrets de Vercel - Basado en tu URL

## 📋 Información Extraída de tu URL

**URL del deployment:** `https://vercel.com/alexis910505s-projects/beautystyle/3YYfCHYBfdZK7Pvru77r6bZ4eGBR`

## ✅ Valores para los Secrets

### 1. VERCEL_ORG_ID

**Valor:** `alexis910505s-projects`

**Cómo lo obtuve:**
- De la URL: `https://vercel.com/alexis910505s-projects/beautystyle/...`
- La parte después de `/` y antes del nombre del proyecto es el Org ID

### 2. VERCEL_PROJECT_ID

**Valor:** `beautystyle`

**Cómo lo obtuve:**
- De la URL: `https://vercel.com/alexis910505s-projects/beautystyle/...`
- El nombre del proyecto es `beautystyle`

**Nota:** También podría ser un ID único (ej: `prj_xxxxx`). Para verificar:
1. Ve a: https://vercel.com/alexis910505s-projects/beautystyle/settings/general
2. Busca "Project ID" o "Project Name"
3. Usa el valor que aparezca ahí

### 3. VERCEL_TOKEN

**Valor:** ⚠️ **Necesitas generarlo manualmente**

**Cómo obtenerlo:**
1. Ve a: https://vercel.com/account/tokens
2. Click en **"Create Token"**
3. Dale un nombre: `GitHub Actions - beautystyle`
4. Selecciona scope: **"Full Account"** (o el que necesites)
5. Click en **"Create Token"**
6. ⚠️ **Copia el token inmediatamente** (solo se muestra una vez)

### 4. NEXT_PUBLIC_API_URL (Opcional pero Recomendado)

**Valor:** ⚠️ **Necesitas la URL de tu backend**

**Ejemplos:**
- Si usas ngrok: `https://tu-url.ngrok-free.dev/v1`
- Si usas Railway: `https://tu-proyecto.railway.app/v1`
- Si usas Render: `https://tu-proyecto.onrender.com/v1`

**Cómo verificar:**
1. Ve a tu proyecto en Vercel
2. Ve a **Settings** > **Environment Variables**
3. Busca `NEXT_PUBLIC_API_URL`
4. O usa la URL que configuraste anteriormente

## 🔧 Configurar en GitHub

### Paso 1: Ir a Secrets

Ve a: **https://github.com/Alexis910505/beautystyle/settings/secrets/actions**

### Paso 2: Agregar cada Secret

Click en **"New repository secret"** y agrega:

**Secret 1: VERCEL_ORG_ID**
- Name: `VERCEL_ORG_ID`
- Value: `alexis910505s-projects`
- Click en **"Add secret"**

**Secret 2: VERCEL_PROJECT_ID**
- Name: `VERCEL_PROJECT_ID`
- Value: `beautystyle`
- Click en **"Add secret"`

**Secret 3: VERCEL_TOKEN**
- Name: `VERCEL_TOKEN`
- Value: (el token que generaste en https://vercel.com/account/tokens)
- Click en **"Add secret"**

**Secret 4: NEXT_PUBLIC_API_URL (Opcional)**
- Name: `NEXT_PUBLIC_API_URL`
- Value: (URL de tu backend, ej: `https://tu-backend.railway.app/v1`)
- Click en **"Add secret"**

## ✅ Verificar Project ID Correcto

Para asegurarte de que el `PROJECT_ID` sea correcto:

1. Ve a: **https://vercel.com/alexis910505s-projects/beautystyle/settings/general**
2. Busca la sección **"Project ID"** o **"Project Name"**
3. Si ves un ID único (ej: `prj_xxxxxxxxxxxxx`), úsalo en lugar de `beautystyle`
4. Si solo ves el nombre `beautystyle`, entonces ese es el correcto

## 🧪 Probar el Workflow

Después de configurar los secrets:

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
2. Selecciona **"Deploy Backoffice to Vercel"**
3. Click en **"Run workflow"**
4. Selecciona la rama **`main`**
5. Click en **"Run workflow"**
6. Verifica que el job **"deploy"** se ejecute (no solo "build-only")

## 📋 Resumen

**Valores confirmados de tu URL:**
- ✅ `VERCEL_ORG_ID` = `alexis910505s-projects`
- ✅ `VERCEL_PROJECT_ID` = `beautystyle` (verificar en Settings si hay un ID único)

**Valores que necesitas obtener:**
- ⚠️ `VERCEL_TOKEN` = Generar en https://vercel.com/account/tokens
- ⚠️ `NEXT_PUBLIC_API_URL` = URL de tu backend (si la tienes configurada)

## 🔗 Enlaces Útiles

- **Tu proyecto en Vercel:** https://vercel.com/alexis910505s-projects/beautystyle
- **Settings del proyecto:** https://vercel.com/alexis910505s-projects/beautystyle/settings/general
- **Environment Variables:** https://vercel.com/alexis910505s-projects/beautystyle/settings/environment-variables
- **Crear Token:** https://vercel.com/account/tokens
- **Secrets en GitHub:** https://github.com/Alexis910505/beautystyle/settings/secrets/actions
