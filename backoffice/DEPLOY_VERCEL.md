# 🚀 Desplegar Backoffice en Vercel - Guía Paso a Paso

## 🎯 Objetivo

Hacer que el backoffice sea accesible desde internet en una URL pública.

## ✅ Requisitos Previos

- ✅ Cuenta de GitHub (ya la tienes)
- ✅ Backend funcionando en: `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
- ✅ Código del backoffice en GitHub

## 📋 Pasos para Desplegar

### Paso 1: Crear Cuenta en Vercel

1. Ve a https://vercel.com
2. Click en **"Sign Up"**
3. Selecciona **"Continue with GitHub"**
4. Autoriza a Vercel a acceder a tus repositorios

### Paso 2: Importar Proyecto

1. En el dashboard de Vercel, click en **"Add New Project"**
2. Selecciona el repositorio **`beautystyle`** (o `beautystyle-backoffice` si es un repo separado)
3. Click en **"Import"**

### Paso 3: Configurar el Proyecto

En la pantalla de configuración:

1. **Framework Preset:** Selecciona **Next.js** (debería detectarlo automáticamente)

2. **Root Directory:** 
   ```
   backoffice
   ```
   ⚠️ **IMPORTANTE:** Debes especificar `backoffice` como directorio raíz

3. **Build Command:** (dejar por defecto)
   ```
   npm run build
   ```

4. **Output Directory:** (dejar por defecto)
   ```
   .next
   ```

5. **Install Command:** (dejar por defecto)
   ```
   npm install
   ```

### Paso 4: Configurar Variables de Entorno

**ANTES de hacer click en "Deploy"**, agrega las variables de entorno:

1. Click en **"Environment Variables"**
2. Agrega:
   - **Key:** `NEXT_PUBLIC_API_URL`
   - **Value:** `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
   - **Environment:** Selecciona todas (Production, Preview, Development)
3. Click en **"Add"**

### Paso 5: Deploy

1. Click en **"Deploy"**
2. Vercel comenzará a construir y desplegar tu aplicación
3. Espera 2-3 minutos mientras se completa el proceso

### Paso 6: Obtener URL

Una vez completado el deploy:

1. Verás una pantalla de éxito
2. Tu URL será algo como:
   ```
   https://beautystyle-backoffice.vercel.app
   ```
   o
   ```
   https://beautystyle-backoffice-[hash].vercel.app
   ```

3. **¡Listo!** Tu backoffice ya está accesible desde internet 🎉

## 🔗 Compartir la URL

Puedes compartir esta URL con cualquier persona:
```
https://tu-proyecto.vercel.app
```

Cualquiera podrá acceder desde cualquier lugar del mundo.

## 🔄 Actualizaciones Automáticas

Cada vez que hagas `git push` a la rama `main`:
- Vercel detectará los cambios automáticamente
- Reconstruirá y redesplegará la aplicación
- La URL se actualizará con los nuevos cambios

## ⚙️ Configuración Adicional

### Dominio Personalizado (Opcional)

1. Ve a **Settings** > **Domains**
2. Agrega tu dominio personalizado (ej: `backoffice.tu-dominio.com`)
3. Sigue las instrucciones para configurar DNS

### Variables de Entorno Adicionales

Si necesitas agregar más variables:
1. Ve a **Settings** > **Environment Variables**
2. Agrega las que necesites
3. Vercel redesplegará automáticamente

## 🧪 Verificar que Funciona

1. Abre la URL de Vercel en tu navegador
2. Intenta hacer login
3. Verifica que las peticiones lleguen al backend
4. Revisa la consola del navegador (F12) para ver errores

## ⚠️ Importante sobre Ngrok

- La URL de ngrok es **temporal** y cambia cada vez que reinicias ngrok
- Si cambias la URL de ngrok, actualiza la variable de entorno en Vercel
- Para producción permanente, despliega el backend en Railway/Render

## 📚 Más Información

- [DEPLOY_BACKOFFICE.md](../docs/DEPLOY_BACKOFFICE.md) - Guía completa de deploy
- [DEPLOY_BACKEND.md](../docs/DEPLOY_BACKEND.md) - Deploy permanente del backend

## 🆘 Solución de Problemas

### Error: "Build failed"

**Solución:**
- Verifica que el Root Directory sea `backoffice`
- Revisa los logs de build en Vercel
- Asegúrate de que `package.json` tenga el script `build`

### Error: "Cannot connect to API"

**Solución:**
- Verifica que `NEXT_PUBLIC_API_URL` esté configurada
- Verifica que el backend esté corriendo y accesible
- Verifica CORS en el backend

### La URL no carga

**Solución:**
- Espera unos minutos (primer deploy puede tardar)
- Revisa el estado del deploy en Vercel
- Verifica los logs de build
