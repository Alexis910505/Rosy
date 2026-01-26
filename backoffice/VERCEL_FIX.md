# 🔧 Solución Definitiva para Error 404 en Vercel

## ⚠️ Problema Común: Root Directory

El error 404 en `https://beautystyle-backoffice.vercel.app/` generalmente se debe a que Vercel no encuentra los archivos porque el **Root Directory** no está configurado.

## ✅ Solución Paso a Paso

### 1. Verificar Root Directory en Vercel

1. Ve a: https://vercel.com/dashboard
2. Selecciona tu proyecto `beautystyle-backoffice`
3. Click en **Settings** (⚙️)
4. Scroll hasta **General**
5. Busca **"Root Directory"**
6. **DEBE estar configurado como:**
   ```
   backoffice
   ```
7. Si está vacío o tiene otro valor:
   - Click en **Edit**
   - Escribe: `backoffice`
   - Click en **Save**

### 2. Verificar Variables de Entorno

1. En Settings, ve a **Environment Variables**
2. Verifica que exista:
   - **Key:** `NEXT_PUBLIC_API_URL`
   - **Value:** `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
   - **Environments:** Production, Preview, Development (todas)
3. Si no existe, agrégalo

### 3. Eliminar y Recrear el Proyecto (Si nada funciona)

Si después de configurar el Root Directory sigue el 404:

1. **Eliminar proyecto actual:**
   - Settings > General > Scroll hasta abajo
   - Click en **"Delete Project"**
   - Confirma

2. **Crear nuevo proyecto:**
   - Click en **"Add New Project"**
   - Selecciona el repositorio `beautystyle` (o `beautystyle-backoffice`)
   - **IMPORTANTE:** En la pantalla de configuración:
     - **Framework Preset:** Next.js
     - **Root Directory:** `backoffice` ⚠️ **ESTO ES CRÍTICO**
     - **Build Command:** `npm run build` (dejar por defecto)
     - **Output Directory:** `.next` (dejar por defecto)
     - **Install Command:** `npm install` (dejar por defecto)

3. **Agregar variable de entorno ANTES de deploy:**
   - Click en **"Environment Variables"**
   - Agrega:
     ```
     NEXT_PUBLIC_API_URL = https://bilateral-nosebanded-erma.ngrok-free.dev/v1
     ```
   - Selecciona todos los ambientes
   - Click en **"Add"**

4. **Deploy:**
   - Click en **"Deploy"**
   - Espera a que termine

### 4. Verificar Build Localmente

Antes de hacer deploy, verifica que el build funciona:

```bash
cd backoffice
npm install
npm run build
npm start
```

Si el build falla localmente, corrige los errores primero.

## 🔍 Verificar que Funciona

Después del deploy:

1. Abre: `https://beautystyle-backoffice.vercel.app`
2. Deberías ver la página de login o ser redirigido a `/login`
3. Si ves 404, verifica:
   - Root Directory está como `backoffice`
   - Build logs no tienen errores
   - Variables de entorno están configuradas

## 📋 Checklist Completo

- [ ] Root Directory configurado como `backoffice` en Vercel
- [ ] Variable `NEXT_PUBLIC_API_URL` configurada
- [ ] Build funciona localmente (`npm run build`)
- [ ] Archivo `src/app/page.tsx` existe
- [ ] Archivo `src/app/layout.tsx` existe
- [ ] Carpeta `public` existe (puede estar vacía)
- [ ] `package.json` tiene script `build`
- [ ] `next.config.js` no tiene `output: 'export'` activado

## 🆘 Si Sigue el 404

Comparte esta información:

1. **Screenshot de Root Directory** en Vercel Settings
2. **Build Logs** del último deployment (copiar texto completo)
3. **Resultado de `npm run build`** localmente
4. **URL exacta** donde ocurre el 404

## 🔄 Alternativa: Usar Subdirectorio en el Repo

Si el problema persiste, puedes crear un repositorio separado solo para el backoffice:

1. Crea nuevo repo: `beautystyle-backoffice`
2. Copia solo la carpeta `backoffice/` al nuevo repo
3. Despliega ese repo en Vercel (sin necesidad de Root Directory)

## 📚 Más Información

- [SOLUCION_404.md](../docs/SOLUCION_404.md) - Guía completa
- [DEPLOY_VERCEL.md](./DEPLOY_VERCEL.md) - Guía de deploy
