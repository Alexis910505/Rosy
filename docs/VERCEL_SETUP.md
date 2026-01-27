# Guía de Configuración de Vercel para Backoffice

## 🚀 Crear Proyecto en Vercel

### Paso 1: Crear el Proyecto

1. Ve a https://vercel.com/new
2. Haz clic en **"Import Git Repository"**
3. Selecciona el repositorio: `Alexis910505/beautystyle`
4. Haz clic en **"Import"**

### Paso 2: Configurar el Proyecto

En la pantalla de configuración:

- **Project Name**: `beautystyle-backoffice` (o el nombre que prefieras)
- **Root Directory**: `backoffice` ⚠️ **IMPORTANTE**
- **Framework Preset**: `Next.js` (debería detectarse automáticamente)
- **Build Command**: `npm run build` (debería estar por defecto)
- **Output Directory**: `.next` (debería estar por defecto)
- **Install Command**: `npm install` (debería estar por defecto)

### Paso 3: Variables de Entorno

En la sección **"Environment Variables"**, agrega:

```
NEXT_PUBLIC_API_URL=https://tu-backend-url.com/v1
```

(Reemplaza con la URL real de tu backend)

### Paso 4: Obtener los IDs

Después de crear el proyecto:

1. **Project ID**:
   - Ve a **Settings** > **General**
   - Busca **"Project ID"**
   - Cópialo (ejemplo: `prj_xxxxxxxxxxxxx`)

2. **Team ID (ORG_ID)**:
   - Ve a **Account Settings** (icono de usuario arriba a la derecha)
   - En la sección **"Team"**, busca **"Team ID"**
   - Si estás en una cuenta personal, el Team ID es tu **User ID**
   - Cópialo (ejemplo: `team_xxxxxxxxxxxxx` o `user_xxxxxxxxxxxxx`)

3. **Vercel Token**:
   - Ve a https://vercel.com/account/tokens
   - Haz clic en **"Create Token"**
   - Dale un nombre (ej: `github-actions`)
   - Selecciona el scope: **Full Account** o **Deployments**
   - Cópialo (ejemplo: `xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`)

### Paso 5: Configurar Secrets en GitHub

1. Ve a tu repositorio en GitHub: https://github.com/Alexis910505/beautystyle
2. Ve a **Settings** > **Secrets and variables** > **Actions**
3. Agrega los siguientes secrets:

   - **VERCEL_TOKEN**: El token que copiaste en el paso anterior
   - **VERCEL_ORG_ID**: El Team ID o User ID que copiaste
   - **VERCEL_PROJECT_ID**: El Project ID que copiaste

### Paso 6: Verificar

1. Haz un push a la rama `main` o ejecuta el workflow manualmente
2. El workflow debería desplegar automáticamente a Vercel

## 🔍 Verificar IDs desde la CLI

Si prefieres usar la CLI de Vercel:

```bash
cd backoffice
npm install -g vercel

# Autenticarse
vercel login

# Ver equipos/organizaciones
vercel teams ls

# Ver proyectos
vercel projects ls

# Vincular proyecto (esto creará un archivo .vercel/project.json)
vercel link
```

Después de `vercel link`, puedes ver los IDs en:
- `.vercel/project.json` → contiene `projectId` y `orgId`

## ❌ Solución de Problemas

### Error: "Project not found"

**Causas posibles:**
1. El proyecto no existe en Vercel
2. El PROJECT_ID es incorrecto
3. El proyecto está en otra organización

**Solución:**
- Sigue los pasos 1-4 para crear el proyecto
- Verifica que los IDs sean correctos
- Asegúrate de que el proyecto esté en la organización correcta

### Error: "Authentication failed"

**Causa:** El VERCEL_TOKEN es inválido o expiró

**Solución:**
- Genera un nuevo token en https://vercel.com/account/tokens
- Actualiza el secret VERCEL_TOKEN en GitHub

### Error: "Organization not found"

**Causa:** El VERCEL_ORG_ID es incorrecto

**Solución:**
- Verifica el Team ID en Account Settings
- Si estás en una cuenta personal, usa tu User ID
- Actualiza el secret VERCEL_ORG_ID en GitHub

## 📝 Notas

- El proyecto debe estar en la misma organización que el token tiene acceso
- Si cambias de organización, actualiza el VERCEL_ORG_ID
- El Root Directory debe ser `backoffice` para que Vercel encuentre el `package.json`
