# 🔧 Solución: Cambiar Rama en Vercel Sin Opción Visible

## 🎯 Situación

No encuentras la opción "Production Branch" en Settings. Esto puede pasar en algunas versiones de Vercel o planes.

## ✅ Solución: Deploy Manual desde Rama `main`

La forma más directa es hacer un **deploy manual** desde la rama `main`. Esto forzará a Vercel a usar `main` como rama de producción.

## 📋 Pasos para Deploy Manual

### Paso 1: Ir a Deployments

1. En la parte superior de Vercel, click en la pestaña **"Deployments"**
2. Verás una lista de todos los deployments

### Paso 2: Crear Nuevo Deployment

1. Busca el botón **"Create Deployment"** o **"Deploy"** (arriba a la derecha)
2. O busca un botón grande que diga **"Add New..."** o **"Deploy"**

3. **Click en ese botón**

### Paso 3: Configurar el Deployment

1. Te pedirá seleccionar:
   - **Repository:** `beautystyle` o `Alexis910505/beautystyle`
   - **Branch:** Selecciona **`main`** (NO `master`)
   - **Root Directory:** `backoffice`
   - **Framework:** Next.js (debería detectarse automáticamente)

2. **Click en "Deploy"** o **"Create Deployment"**

### Paso 4: Verificar

1. Espera a que termine el deployment
2. En los logs deberías ver:
   ```
   Cloning github.com/Alexis910505/beautystyle (Branch: main, Commit: ...)
   ```
3. Si ves `Branch: main`, **¡funcionó!** ✅

## 🔄 Solución Alternativa: Push a `main`

Si no puedes hacer deploy manual, simplemente haz un push a `main`:

1. Asegúrate de estar en `main`:
   ```bash
   git checkout main
   git pull origin main
   ```

2. Haz cualquier cambio pequeño (o sin cambios):
   ```bash
   # Opción 1: Sin cambios, solo forzar
   git commit --allow-empty -m "chore: trigger deployment from main"
   git push origin main
   ```

3. Vercel detectará el push y creará un deployment desde `main`

## 🎯 Método Más Seguro: Usar Vercel CLI

Si tienes acceso a la terminal:

1. **Instalar Vercel CLI:**
   ```bash
   npm i -g vercel
   ```

2. **Login:**
   ```bash
   vercel login
   ```

3. **Link al proyecto:**
   ```bash
   cd backoffice
   vercel link
   ```

4. **Deploy desde main:**
   ```bash
   git checkout main
   vercel --prod
   ```

## ⚠️ Sobre "Deployment Failed"

Veo que hay un mensaje "Deployment Failed". Esto puede ser porque:
- El deployment anterior usó la rama `master` que puede tener problemas
- O hay un error en el build

**Solución:**
1. Haz un nuevo deployment desde `main` (método arriba)
2. Esto debería resolver el problema

## ✅ Después del Deploy desde `main`

Una vez que hagas un deployment exitoso desde `main`:
- ✅ Vercel recordará que `main` es la rama activa
- ✅ Los próximos pushes a `main` crearán deployments automáticamente
- ✅ La rama de producción se actualizará a `main` automáticamente

## 🔍 Verificar Rama Actual

Para ver qué rama está usando Vercel:

1. Ve a **Deployments**
2. Click en el último deployment
3. En la información del deployment, busca:
   - **Branch:** `main` o `master`
   - O en los logs: `Cloning ... (Branch: ...)`

## 📚 Más Información

- [GUIA_VERCEL_PASO_A_PASO.md](./GUIA_VERCEL_PASO_A_PASO.md) - Guía completa
- [VERCEL_FIX.md](./VERCEL_FIX.md) - Solución de problemas
