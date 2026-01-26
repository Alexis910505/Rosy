# ✅ Verificar Configuración Vercel + GitHub Actions

## 📋 Estado Actual de la Configuración

### ✅ GitHub Actions Workflow

**Archivo:** `.github/workflows/deploy-backoffice.yml`

**Configuración:**
- ✅ Se ejecuta en push a `main` cuando cambian archivos en `backoffice/**`
- ✅ Usa `amondnet/vercel-action@v25` para desplegar
- ✅ Requiere secrets: `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`
- ✅ Tiene job `build-only` si los secrets no están configurados

**Secrets Requeridos:**
1. `VERCEL_TOKEN` - Token de autenticación de Vercel
2. `VERCEL_ORG_ID` - ID de tu organización/equipo en Vercel
3. `VERCEL_PROJECT_ID` - ID del proyecto en Vercel
4. `NEXT_PUBLIC_API_URL` (opcional) - URL del backend API

### ✅ Configuración de Vercel

**Archivo:** `backoffice/vercel.json`

```json
{
  "buildCommand": "npm run build",
  "devCommand": "npm run dev",
  "installCommand": "npm install",
  "framework": "nextjs"
}
```

✅ **Correcto:** Framework detectado como Next.js

**Archivo:** `backoffice/next.config.js`

✅ **Correcto:**
- No tiene `output: 'export'` (correcto para Vercel)
- `trailingSlash: false` (correcto para Vercel)
- Headers de seguridad configurados

## 🔍 Verificar que Todo Esté Correcto

### Paso 1: Verificar Secrets en GitHub

1. Ve a: **https://github.com/Alexis910505/beautystyle/settings/secrets/actions**
2. Verifica que tengas estos secrets:
   - ✅ `VERCEL_TOKEN`
   - ✅ `VERCEL_ORG_ID`
   - ✅ `VERCEL_PROJECT_ID`
   - ⚠️ `NEXT_PUBLIC_API_URL` (opcional, pero recomendado)

### Paso 2: Obtener los Valores de Vercel

#### Obtener VERCEL_TOKEN

1. Ve a: **https://vercel.com/account/tokens**
2. Click en **"Create Token"**
3. Dale un nombre (ej: "GitHub Actions")
4. Copia el token generado
5. ⚠️ **Importante:** Solo se muestra una vez, guárdalo bien

#### Obtener VERCEL_ORG_ID

1. Ve a: **https://vercel.com/[tu-usuario]/settings**
2. O ve a tu proyecto en Vercel
3. En la URL verás algo como: `https://vercel.com/[ORG_ID]/[PROJECT_NAME]`
4. El `ORG_ID` es tu username o el nombre de tu equipo

**Alternativa:**
```bash
# Instalar Vercel CLI
npm i -g vercel

# Login
vercel login

# Ver información
vercel whoami
```

#### Obtener VERCEL_PROJECT_ID

1. Ve a tu proyecto en Vercel: **https://vercel.com/[tu-usuario]/[nombre-proyecto]**
2. Ve a **Settings** > **General**
3. Busca **"Project ID"** o **"Project Name"**
4. El Project ID es el nombre del proyecto o un ID único

**Alternativa con CLI:**
```bash
cd backoffice
vercel link
# Te mostrará el Project ID
```

### Paso 3: Verificar Configuración en Vercel Dashboard

1. Ve a tu proyecto en Vercel
2. Ve a **Settings** > **General**
3. Verifica:
   - ✅ **Root Directory:** `backoffice` (IMPORTANTE)
   - ✅ **Framework Preset:** `Next.js`
   - ✅ **Build Command:** `npm run build` (o dejar vacío para auto-detect)
   - ✅ **Output Directory:** `.next` (o dejar vacío)
   - ✅ **Install Command:** `npm install` (o dejar vacío)

4. Ve a **Settings** > **Git**
   - ✅ **Production Branch:** `main` (o `master`)
   - ✅ **Connected Repository:** `Alexis910505/beautystyle`

5. Ve a **Settings** > **Environment Variables**
   - ✅ Verifica que `NEXT_PUBLIC_API_URL` esté configurada
   - ✅ Debe apuntar a tu backend (ej: `https://tu-backend.railway.app/v1`)

## ⚠️ Posibles Problemas y Soluciones

### Problema 1: Workflow no se ejecuta

**Solución:**
- Verifica que estés haciendo push a `main`
- Verifica que los cambios sean en `backoffice/**`
- Verifica que el workflow esté en `.github/workflows/deploy-backoffice.yml`

### Problema 2: Workflow ejecuta pero falla

**Causas comunes:**
1. **Secrets incorrectos:**
   - Verifica que `VERCEL_TOKEN` sea válido
   - Verifica que `VERCEL_ORG_ID` sea correcto
   - Verifica que `VERCEL_PROJECT_ID` sea correcto

2. **Root Directory incorrecto:**
   - En Vercel Dashboard > Settings > General
   - Verifica que **Root Directory** sea `backoffice`

3. **Build falla:**
   - Revisa los logs del workflow
   - Verifica que `NEXT_PUBLIC_API_URL` esté configurada

### Problema 3: Deploy funciona pero la app no carga

**Causas comunes:**
1. **Variable de entorno faltante:**
   - Verifica que `NEXT_PUBLIC_API_URL` esté en Vercel Environment Variables
   - Debe apuntar a tu backend en producción

2. **CORS en el backend:**
   - Verifica que el backend permita requests desde tu dominio de Vercel
   - Ej: `https://*.vercel.app`, `https://tu-proyecto.vercel.app`

## 🔄 Flujo de Despliegue

### Automático (con GitHub Actions)

1. Haces push a `main` con cambios en `backoffice/**`
2. GitHub Actions detecta el cambio
3. Se ejecuta el workflow `Deploy Backoffice to Vercel`
4. Si los secrets están configurados:
   - ✅ Instala dependencias
   - ✅ Hace build
   - ✅ Despliega a Vercel usando `vercel-action`
5. Vercel recibe el deploy y lo publica

### Manual (desde Vercel)

1. Vercel está conectado a tu repositorio
2. Cuando haces push a `main`, Vercel detecta el cambio automáticamente
3. Vercel hace build y deploy automáticamente
4. ✅ No necesitas GitHub Actions si Vercel está conectado directamente

## 🤔 ¿Necesitas GitHub Actions si Vercel está Conectado?

**Respuesta corta:** No necesariamente.

**Si Vercel está conectado directamente a GitHub:**
- ✅ Vercel detecta automáticamente los pushes
- ✅ Vercel hace build y deploy automáticamente
- ⚠️ GitHub Actions sería redundante

**Si quieres usar GitHub Actions:**
- ✅ Útil para CI/CD más complejo
- ✅ Útil para hacer build antes de desplegar
- ✅ Útil para validaciones adicionales

**Recomendación:**
- Si Vercel está conectado directamente, puedes **desactivar GitHub Actions** o dejarlo como respaldo
- Si prefieres control total, usa **GitHub Actions** y desactiva el auto-deploy de Vercel

## ✅ Checklist de Verificación

- [ ] Secrets configurados en GitHub:
  - [ ] `VERCEL_TOKEN`
  - [ ] `VERCEL_ORG_ID`
  - [ ] `VERCEL_PROJECT_ID`
  - [ ] `NEXT_PUBLIC_API_URL` (opcional pero recomendado)
- [ ] Configuración en Vercel Dashboard:
  - [ ] Root Directory: `backoffice`
  - [ ] Framework: `Next.js`
  - [ ] Production Branch: `main`
  - [ ] Repository conectado
  - [ ] Environment Variables configuradas
- [ ] Workflow en GitHub Actions:
  - [ ] Archivo existe: `.github/workflows/deploy-backoffice.yml`
  - [ ] Se ejecuta en push a `main`
  - [ ] Detecta cambios en `backoffice/**`
- [ ] Prueba de despliegue:
  - [ ] Hacer push a `main`
  - [ ] Verificar que el workflow se ejecute
  - [ ] Verificar que Vercel reciba el deploy
  - [ ] Verificar que la app funcione en producción

## 📋 Resumen

**Configuración actual:**
- ✅ Workflow de GitHub Actions configurado
- ✅ `vercel.json` configurado correctamente
- ✅ `next.config.js` configurado para Vercel

**Para que funcione:**
1. ✅ Configurar secrets en GitHub
2. ✅ Verificar configuración en Vercel Dashboard
3. ✅ Hacer push a `main` y verificar que se despliegue

**Nota:** Si Vercel está conectado directamente a GitHub, el workflow de GitHub Actions puede ser redundante, pero no causa problemas si está configurado correctamente.
