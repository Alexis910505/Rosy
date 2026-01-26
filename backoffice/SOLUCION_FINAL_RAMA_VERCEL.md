# ✅ Solución Final: Cambiar Rama en Vercel (Sin Opción Visible)

## 🎯 Situación

No encuentras la opción "Production Branch" en ninguna sección de Settings. Esto puede pasar en algunas versiones de Vercel.

## ✅ Solución: Deploy Manual desde `main`

La forma más directa y garantizada es hacer un **deploy manual** desde la rama `main`.

## 📋 Pasos para Deploy Manual

### Paso 1: Ir a Deployments

1. En la parte superior de Vercel, click en la pestaña **"Deployments"**
2. Verás una lista de todos los deployments

### Paso 2: Buscar Botón de Deploy

Busca uno de estos botones:
- **"Create Deployment"** (arriba a la derecha)
- **"Deploy"** (botón grande)
- **"Add New..."** 
- O un botón **"+"** (plus)

### Paso 3: Configurar el Deployment

Cuando hagas click, te pedirá:

1. **Repository:**
   - Selecciona: `beautystyle` o `Alexis910505/beautystyle`

2. **Branch:**
   - **IMPORTANTE:** Selecciona **`main`** (NO `master`)
   - Si no aparece `main`, puede que necesites hacer un push primero

3. **Root Directory:**
   - Escribe: `backoffice`

4. **Framework:**
   - Debería detectar: Next.js automáticamente

5. **Click en "Deploy"** o **"Create Deployment"**

### Paso 4: Verificar

1. Espera a que termine el deployment (2-3 minutos)
2. En los logs deberías ver:
   ```
   Cloning github.com/Alexis910505/beautystyle (Branch: main, Commit: ...)
   ```
3. Si ves `Branch: main`, **¡funcionó!** ✅

## 🔄 Alternativa: Forzar Push a `main`

Si no encuentras el botón de deploy manual, simplemente haz un push a `main`:

```bash
# Asegúrate de estar en main
git checkout main
git pull origin main

# Haz un commit vacío para forzar deployment
git commit --allow-empty -m "chore: trigger deployment from main branch"
git push origin main
```

Vercel detectará el push y creará un deployment desde `main`.

## ⚠️ Sobre el Mensaje "Configuration Settings differ"

El mensaje que ves:
> "Configuration Settings in the current Production deployment differ from your current Project Settings"

Esto significa que hay un deployment antiguo con configuración diferente (probablemente desde `master`).

**Solución:**
- Después de hacer un deployment exitoso desde `main`, este mensaje desaparecerá
- El nuevo deployment desde `main` se convertirá en el deployment de producción

## ✅ Después del Deploy desde `main`

Una vez que hagas un deployment exitoso desde `main`:

1. ✅ Vercel usará `main` como rama de producción automáticamente
2. ✅ Los próximos pushes a `main` crearán deployments automáticamente
3. ✅ No necesitarás cambiar nada más en Settings
4. ✅ El mensaje de "Configuration Settings differ" desaparecerá

## 🎯 Método Más Rápido: Vercel CLI

Si tienes acceso a la terminal, puedes usar Vercel CLI:

```bash
# Instalar Vercel CLI (si no lo tienes)
npm i -g vercel

# Login
vercel login

# Ir a la carpeta del proyecto
cd backoffice

# Link al proyecto (si es primera vez)
vercel link

# Deploy desde main
git checkout main
vercel --prod
```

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

## 💡 Consejo Final

**La forma más fácil es:**
1. Haz un push a `main` (ya lo estás haciendo)
2. Vercel detectará automáticamente y creará un deployment desde `main`
3. Ese deployment se convertirá en producción
4. No necesitas cambiar nada en Settings
