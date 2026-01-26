# ✅ Cambiar Rama en Vercel - Solución Final

## 🎯 Situación Actual

Estás en **Framework Settings**, pero la opción de **"Production Branch"** está en otra sección.

## 📍 Dónde Está la Opción de Rama

### Opción 1: Settings > General (MÁS PROBABLE)

1. En el menú lateral izquierdo de Settings, busca **"General"**
2. Click en **"General"** (NO en "Framework" ni "Git")
3. **Scroll hacia abajo** en la página
4. Busca una sección que diga:
   - **"Production Branch"**
   - O **"Git Branch"**
   - O **"Deployment Branch"**
5. Cambia de `master` a `main`

### Opción 2: Desde Deployments

1. Ve a la pestaña **"Deployments"** (arriba)
2. Busca el último deployment de producción
3. Click en los **3 puntos** (⋯) a la derecha
4. Busca **"Configure"** o **"Settings"**
5. Busca la opción de rama

## 🔄 Solución Alternativa: Hacer Deploy desde `main`

Si no encuentras la opción, puedes forzar un deploy desde `main`:

### Método 1: Push a `main` (Recomendado)

1. Asegúrate de que todos tus cambios estén en `main`:
   ```bash
   git checkout main
   git pull origin main
   ```

2. Haz un pequeño cambio (o sin cambios):
   ```bash
   # Crear un archivo vacío o hacer un cambio mínimo
   echo "" >> backoffice/.vercel-ignore
   git add backoffice/.vercel-ignore
   git commit -m "chore: trigger deployment from main branch"
   git push origin main
   ```

3. Vercel detectará el push a `main` y creará un nuevo deployment
4. Si `main` tiene deployments, Vercel puede actualizar automáticamente la rama de producción

### Método 2: Deploy Manual desde Vercel

1. Ve a **Deployments**
2. Click en **"Create Deployment"** o **"Deploy"** (botón grande)
3. Selecciona:
   - **Branch:** `main`
   - **Root Directory:** `backoffice`
4. Click en **"Deploy"**

## 🎯 Solución Más Directa: Buscar en General

**La opción está casi seguro en Settings > General:**

1. Click en **"General"** en el menú lateral
2. **Scroll completo** hacia abajo
3. Busca **"Production Branch"**
4. Cambia a `main`

## 🔍 Búsqueda Rápida con Ctrl+F

En cualquier página de Settings:

1. Presiona **Ctrl+F** (o Cmd+F en Mac)
2. Busca: **"Production"** o **"Branch"** o **"master"**
3. Esto te llevará directamente a la opción

## ⚠️ Sobre el Mensaje "Configuration Settings differ"

El mensaje que ves:
> "Configuration Settings in the current Production deployment differ from your current Project Settings"

Esto significa que hay un deployment antiguo con configuración diferente. Después de cambiar la rama a `main` y hacer un nuevo deployment, este mensaje desaparecerá.

## ✅ Pasos Recomendados (En Orden)

1. **Primero:** Busca en **Settings > General** → **Production Branch** → Cambiar a `main`
2. **Si no la encuentras:** Haz un push a `main` para forzar un nuevo deployment
3. **Verifica:** En el próximo deployment deberías ver `Branch: main` en los logs

## 📚 Más Información

- [RECONECTAR_REPO_VERCEL.md](./RECONECTAR_REPO_VERCEL.md) - Si quieres reconectar todo
- [GUIA_VERCEL_PASO_A_PASO.md](./GUIA_VERCEL_PASO_A_PASO.md) - Guía completa
