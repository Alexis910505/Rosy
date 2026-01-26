# 🔧 Solución de Error 404 en Vercel

## 🔍 Diagnóstico del Problema

El error 404 en Vercel puede deberse a varias causas. Sigue estos pasos para solucionarlo.

## ✅ Solución 1: Verificar Root Directory

**El problema más común:** El Root Directory no está configurado correctamente.

### Pasos:

1. Ve a tu proyecto en Vercel
2. Click en **Settings**
3. Ve a **General** > **Root Directory**
4. Asegúrate de que esté configurado como:
   ```
   backoffice
   ```
5. Si está vacío o tiene otro valor, cámbialo a `backoffice`
6. Guarda los cambios
7. Ve a **Deployments** y haz click en **Redeploy** en el último deployment

## ✅ Solución 2: Verificar Build Logs

1. Ve a **Deployments** en Vercel
2. Click en el último deployment
3. Revisa los **Build Logs**
4. Busca errores como:
   - "Cannot find module"
   - "Build failed"
   - "Missing dependencies"

### Si hay errores de build:

```bash
# Localmente, prueba el build
cd backoffice
npm install
npm run build
```

Si el build falla localmente, corrige los errores antes de hacer deploy.

## ✅ Solución 3: Verificar Variables de Entorno

1. Ve a **Settings** > **Environment Variables**
2. Verifica que `NEXT_PUBLIC_API_URL` esté configurada:
   ```
   NEXT_PUBLIC_API_URL = https://bilateral-nosebanded-erma.ngrok-free.dev/v1
   ```
3. Asegúrate de que esté en todos los ambientes (Production, Preview, Development)
4. Guarda y redeploy

## ✅ Solución 4: Verificar Rutas de Next.js

El error 404 puede ser porque Next.js no encuentra las rutas. Verifica:

1. **Estructura de carpetas correcta:**
   ```
   backoffice/
   ├── src/
   │   └── app/
   │       ├── page.tsx        ✅ Debe existir
   │       ├── layout.tsx      ✅ Debe existir
   │       ├── login/
   │       │   └── page.tsx    ✅ Debe existir
   │       └── dashboard/
   │           └── page.tsx    ✅ Debe existir
   ```

2. **Verificar que los archivos existan:**
   - `src/app/page.tsx` - Página principal
   - `src/app/login/page.tsx` - Página de login
   - `src/app/dashboard/page.tsx` - Dashboard

## ✅ Solución 5: Rebuild Completo

1. En Vercel, ve a **Deployments**
2. Click en los **3 puntos** del último deployment
3. Selecciona **Redeploy**
4. Marca la opción **"Use existing Build Cache"** como **desactivada**
5. Click en **Redeploy**

Esto forzará un rebuild completo desde cero.

## ✅ Solución 6: Verificar next.config.js

Asegúrate de que `next.config.js` no tenga configuraciones que causen problemas:

```javascript
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  env: {
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000/v1',
  },
  // Solo activar export si es necesario para GitHub Pages
  // output: process.env.NEXT_EXPORT ? 'export' : undefined,
  trailingSlash: true,
  images: {
    unoptimized: process.env.NEXT_EXPORT ? true : false,
  },
}

module.exports = nextConfig
```

## 🧪 Probar Localmente Primero

Antes de hacer deploy, prueba que funcione localmente:

```bash
cd backoffice
npm install
npm run build
npm start
```

Luego abre: `http://localhost:3000`

Si funciona localmente pero no en Vercel, el problema es de configuración en Vercel.

## 🔍 Verificar URL Correcta

Asegúrate de estar accediendo a la URL correcta:

- ✅ URL de Vercel: `https://tu-proyecto.vercel.app`
- ❌ No uses: `https://tu-proyecto.vercel.app/backoffice` (incorrecto)

## 📋 Checklist de Verificación

- [ ] Root Directory configurado como `backoffice`
- [ ] Variables de entorno configuradas
- [ ] Build funciona localmente (`npm run build`)
- [ ] Archivos `page.tsx` existen en las rutas correctas
- [ ] `next.config.js` no tiene configuraciones problemáticas
- [ ] Rebuild completo realizado en Vercel
- [ ] Logs de build revisados sin errores

## 🆘 Si Nada Funciona

1. **Elimina el proyecto en Vercel:**
   - Settings > General > Delete Project

2. **Vuelve a crear el proyecto:**
   - Add New Project
   - Importa el repositorio
   - Configura Root Directory: `backoffice`
   - Agrega variables de entorno
   - Deploy

3. **Verifica los logs detallados:**
   - En Vercel, ve a Functions
   - Revisa si hay errores en tiempo de ejecución

## 📞 Información para Debugging

Si el problema persiste, comparte:

1. **URL de Vercel donde ocurre el 404**
2. **Screenshot de los Build Logs**
3. **Screenshot de la configuración de Root Directory**
4. **Resultado de `npm run build` localmente**

## 🔗 Recursos

- [Vercel Documentation](https://vercel.com/docs)
- [Next.js Deployment](https://nextjs.org/docs/deployment)
- [DEPLOY_VERCEL.md](../backoffice/DEPLOY_VERCEL.md) - Guía de deploy
