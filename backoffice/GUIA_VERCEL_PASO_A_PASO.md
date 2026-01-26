# 🚀 Guía Paso a Paso: Desplegar en Vercel

## 📋 Paso 1: Acceder a Vercel

1. Abre tu navegador
2. Ve a: **https://vercel.com**
3. Click en **"Sign Up"** o **"Log In"** (arriba a la derecha)
4. Selecciona **"Continue with GitHub"**
5. Autoriza a Vercel a acceder a tus repositorios

## 📋 Paso 2: Crear Nuevo Proyecto

1. En el dashboard de Vercel, click en **"Add New Project"** (botón grande)
   - O click en el botón **"+"** arriba a la derecha
   - O ve directamente a: https://vercel.com/new

2. Verás una lista de tus repositorios de GitHub
3. Busca y selecciona: **`beautystyle`**
4. Click en **"Import"**

## 📋 Paso 3: Configurar el Proyecto

### ⚠️ CONFIGURACIÓN CRÍTICA - NO LA SALTES

En la pantalla de configuración verás varios campos:

#### 3.1 Framework Preset
- **Debería detectar automáticamente:** "Next.js"
- Si no, selecciona manualmente: **"Next.js"**

#### 3.2 Root Directory ⚠️ **MUY IMPORTANTE**
- Por defecto estará **vacío**
- **DEBES cambiarlo:**
  1. Click en **"Edit"** o el ícono de lápiz al lado de "Root Directory"
  2. Escribe: `backoffice`
  3. Click en **"Continue"** o fuera del campo

#### 3.3 Build and Output Settings
- **Build Command:** `npm run build` (dejar por defecto)
- **Output Directory:** `.next` (dejar por defecto)
- **Install Command:** `npm install` (dejar por defecto)

## 📋 Paso 4: Configurar Variables de Entorno

**ANTES de hacer click en "Deploy":**

1. Busca la sección **"Environment Variables"**
2. Click en **"Add"** o el botón **"+"**
3. Agrega:
   - **Key (Nombre):** `NEXT_PUBLIC_API_URL`
   - **Value (Valor):** `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
   - **Environments:** Selecciona todas:
     - ✅ Production
     - ✅ Preview
     - ✅ Development
4. Click en **"Add"** o **"Save"**

## 📋 Paso 5: Deploy

1. Revisa que todo esté correcto:
   - ✅ Framework: Next.js
   - ✅ Root Directory: `backoffice`
   - ✅ Variable de entorno agregada
2. Click en el botón grande **"Deploy"**
3. Espera 2-3 minutos mientras Vercel:
   - Instala dependencias
   - Compila el proyecto
   - Despliega la aplicación

## 📋 Paso 6: Obtener la URL

Una vez completado el deploy:

1. Verás una pantalla de éxito con: **"Congratulations!"**
2. Tu URL estará en la parte superior, algo como:
   ```
   https://beautystyle-backoffice.vercel.app
   ```
   o
   ```
   https://beautystyle-backoffice-[hash].vercel.app
   ```
3. **Click en la URL** o cópiala
4. **¡Listo!** Tu backoffice está en internet 🎉

## ✅ Verificar que Funciona

1. Abre la URL en tu navegador
2. Deberías ver:
   - La página de login, O
   - Redirección a `/login`, O
   - El dashboard (si ya estás autenticado)
3. Si ves la página, **¡funciona!** ✅

## 🔄 Actualizaciones Automáticas

Cada vez que hagas `git push` a `main`:
- Vercel detectará los cambios automáticamente
- Creará un nuevo deployment
- La URL se actualizará con los nuevos cambios

## 🎯 Resumen Visual

```
1. Vercel.com → Sign Up/Log In
2. Add New Project
3. Seleccionar repositorio "beautystyle"
4. Configurar:
   - Root Directory: backoffice ⚠️
   - Framework: Next.js
5. Agregar variable:
   - NEXT_PUBLIC_API_URL = https://bilateral-nosebanded-erma.ngrok-free.dev/v1
6. Deploy
7. Obtener URL pública
```

## ⚠️ Errores Comunes

### Error: "Build failed"
- Verifica que Root Directory sea `backoffice`
- Revisa los Build Logs en Vercel

### Error: "404 Not Found"
- Verifica que Root Directory sea `backoffice`
- Haz un redeploy

### Error: "Cannot connect to API"
- Verifica que la variable `NEXT_PUBLIC_API_URL` esté configurada
- Verifica que el backend esté accesible

## 🆘 Si Algo Sale Mal

1. Ve a **Deployments** en Vercel
2. Click en el último deployment
3. Revisa los **Build Logs**
4. Busca errores en rojo
5. Comparte los logs si necesitas ayuda

## 📚 Más Información

- [DEPLOY_VERCEL.md](./DEPLOY_VERCEL.md) - Guía completa
- [VERCEL_FIX.md](./VERCEL_FIX.md) - Solución de problemas
- [SOLUCION_DEPLOYMENT_NOT_FOUND.md](./SOLUCION_DEPLOYMENT_NOT_FOUND.md) - Si el deployment no existe

## 🎉 ¡Listo!

Después de seguir estos pasos, tendrás:
- ✅ URL pública accesible desde internet
- ✅ HTTPS automático
- ✅ Deploy automático en cada push
- ✅ Backoffice funcionando y conectado al backend
