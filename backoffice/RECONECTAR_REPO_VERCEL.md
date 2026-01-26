# 🔄 Reconectar Repositorio en Vercel - Cambiar a Rama `main`

## 🎯 Solución: Reconectar el Repositorio

Si no encuentras la opción "Production Branch", la forma más fácil es **reconectar el repositorio**. Esto te permitirá seleccionar la rama `main` durante la conexión.

## 📋 Pasos Detallados

### Paso 1: Desconectar el Repositorio Actual

1. Ve a **Settings** > **Git** (donde estás ahora)
2. En la sección **"Connected Git Repository"**, busca un botón que diga:
   - **"Disconnect"** 
   - O **"..."** (3 puntos) con opción "Disconnect"
   - O un ícono de "X" o "Desconectar"

3. **Click en "Disconnect"**

4. Vercel te pedirá confirmación:
   - Lee el mensaje de advertencia
   - Confirma que quieres desconectar
   - Click en **"Disconnect"** o **"Confirm"**

### Paso 2: Conectar el Repositorio Nuevamente

1. Después de desconectar, verás un botón grande:
   - **"Connect Git Repository"**
   - O **"Add Git Repository"**
   - O **"Connect Repository"**

2. **Click en ese botón**

3. Selecciona **GitHub** como proveedor (si te pregunta)

4. Si te pide autorización, autoriza a Vercel

5. Verás una lista de tus repositorios

6. **Busca y selecciona:** `beautystyle` o `Alexis910505/beautystyle`

7. **Click en "Import"** o **"Connect"**

### Paso 3: Configurar Durante la Conexión

**⚠️ IMPORTANTE:** Durante el proceso de conexión, Vercel te mostrará opciones de configuración:

1. **Framework Preset:**
   - Debería detectar automáticamente: **Next.js**
   - Si no, selecciónalo manualmente

2. **Root Directory:**
   - **DEBE ser:** `backoffice`
   - Si está vacío, escríbelo: `backoffice`

3. **Production Branch:**
   - **Selecciona:** `main` (NO `master`)
   - Si no aparece, busca en el dropdown

4. **Build Settings:**
   - Build Command: `npm run build`
   - Output Directory: `.next`
   - Install Command: `npm install`

5. **Variables de Entorno:**
   - Agrega: `NEXT_PUBLIC_API_URL = https://bilateral-nosebanded-erma.ngrok-free.dev/v1`

6. **Click en "Deploy"** o **"Continue"**

### Paso 4: Verificar

1. Espera a que termine el deployment
2. En los logs, deberías ver:
   ```
   Cloning github.com/Alexis910505/beautystyle (Branch: main, Commit: ...)
   ```
3. Si ves `Branch: main`, **¡funcionó!** ✅

## 🎯 Resumen Visual

```
Settings > Git
  → Disconnect (desconectar repositorio actual)
  → Connect Git Repository (conectar de nuevo)
  → Seleccionar: beautystyle
  → Configurar:
     - Root Directory: backoffice
     - Production Branch: main ⚠️
     - Framework: Next.js
  → Deploy
```

## ⚠️ Importante Durante la Reconexión

**NO olvides configurar:**
- ✅ Root Directory: `backoffice`
- ✅ Production Branch: `main` (NO `master`)
- ✅ Variable de entorno: `NEXT_PUBLIC_API_URL`

## 🔍 Si No Aparece la Opción de Rama

Si durante la conexión no ves la opción de "Production Branch":

1. **Continúa con el deploy**
2. Después del primer deploy, ve a **Settings** > **General**
3. Busca **"Production Branch"** (ahora debería aparecer)
4. Cámbiala a `main`
5. Haz un **Redeploy**

## ✅ Después de Reconectar

- ✅ El repositorio estará conectado a la rama `main`
- ✅ Los próximos deployments usarán `main` automáticamente
- ✅ Todo funcionará igual que antes, pero con la rama correcta

## 🆘 Si Algo Sale Mal

1. **No te preocupes**, puedes reconectar las veces que necesites
2. **Los deployments anteriores** no se eliminan
3. **Solo se crea un nuevo deployment** con la configuración correcta

## 📚 Más Información

- [GUIA_VERCEL_PASO_A_PASO.md](./GUIA_VERCEL_PASO_A_PASO.md) - Guía completa de deploy
- [CAMBIAR_RAMA_VERCEL.md](./CAMBIAR_RAMA_VERCEL.md) - Cambiar rama sin reconectar
