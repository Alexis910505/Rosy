# 🚀 Desplegar Backoffice en Internet

Guía para desplegar el panel de administración (backoffice) en internet usando Vercel o GitHub Pages.

## 🎯 Opciones de Deploy

### Opción 1: Vercel (Recomendado) ⭐

**Vercel** es la plataforma creada por los mismos desarrolladores de Next.js. Es la opción más fácil y profesional.

#### Ventajas:
- ✅ Deploy automático desde GitHub
- ✅ SSL/HTTPS automático
- ✅ CDN global
- ✅ Preview deployments para PRs
- ✅ Configuración mínima
- ✅ Gratis para proyectos personales

#### Pasos:

1. **Crear cuenta en Vercel:**
   - Ve a https://vercel.com
   - Inicia sesión con tu cuenta de GitHub

2. **Importar proyecto:**
   - Click en "Add New Project"
   - Selecciona el repositorio `beautystyle-backoffice` (o el repositorio padre)
   - Configura:
     - **Framework Preset:** Next.js
     - **Root Directory:** `backoffice`
     - **Build Command:** `npm run build`
     - **Output Directory:** `.next`
     - **Install Command:** `npm install`

3. **Configurar Variables de Entorno:**
   - En la configuración del proyecto, ve a "Environment Variables"
   - Agrega:
     ```
     NEXT_PUBLIC_API_URL = https://tu-api-backend.com/v1
     ```
   - Reemplaza con la URL de tu backend en producción

4. **Deploy:**
   - Click en "Deploy"
   - Vercel construirá y desplegará automáticamente
   - Obtendrás una URL como: `https://beautystyle-backoffice.vercel.app`

5. **Dominio Personalizado (Opcional):**
   - En "Settings" > "Domains"
   - Agrega tu dominio personalizado
   - Sigue las instrucciones para configurar DNS

#### Deploy Automático con GitHub Actions:

Ya está configurado el workflow `.github/workflows/deploy-backoffice.yml`. Solo necesitas:

1. **Obtener tokens de Vercel:**
   ```bash
   # Instalar Vercel CLI
   npm i -g vercel
   
   # Login
   vercel login
   
   # Obtener tokens
   vercel link
   ```

2. **Agregar secrets en GitHub:**
   - Ve a tu repositorio en GitHub
   - Settings > Secrets and variables > Actions
   - Agrega:
     - `VERCEL_TOKEN`: Token de Vercel
     - `VERCEL_ORG_ID`: ID de tu organización
     - `VERCEL_PROJECT_ID`: ID del proyecto
     - `NEXT_PUBLIC_API_URL`: URL de tu API

3. **Push a main:**
   ```bash
   git push origin main
   ```
   - El workflow se ejecutará automáticamente

### Opción 2: GitHub Pages

GitHub Pages es gratuito pero requiere export estático de Next.js.

#### Configuración:

1. **Actualizar next.config.js:**
   ```javascript
   output: 'export',
   trailingSlash: true,
   images: {
     unoptimized: true,
   },
   ```

2. **Agregar script de build:**
   ```json
   "scripts": {
     "export": "next build && next export"
   }
   ```

3. **Configurar GitHub Pages:**
   - Ve a Settings > Pages
   - Source: GitHub Actions
   - El workflow `.github/workflows/deploy-backoffice-pages.yml` se encargará del deploy

4. **URL resultante:**
   - `https://alexis910505.github.io/beautystyle-backoffice/`

#### Limitaciones:
- ⚠️ No soporta Server-Side Rendering (SSR)
- ⚠️ No soporta API Routes
- ⚠️ Requiere export estático
- ⚠️ Algunas características de Next.js no funcionarán

### Opción 3: Netlify

Similar a Vercel, también muy fácil de usar.

#### Pasos:

1. **Crear cuenta:** https://netlify.com
2. **Importar desde GitHub:** Selecciona el repositorio
3. **Configurar:**
   - Build command: `cd backoffice && npm run build`
   - Publish directory: `backoffice/.next`
4. **Variables de entorno:** Agrega `NEXT_PUBLIC_API_URL`

## 🔧 Configuración de Producción

### Variables de Entorno

Crea un archivo `.env.production` o configura en la plataforma:

```env
NEXT_PUBLIC_API_URL=https://api.beautystyle.com/v1
```

**Importante:** Las variables que empiezan con `NEXT_PUBLIC_` son accesibles en el cliente.

### URL del Backend

Asegúrate de que tu backend esté desplegado y accesible desde internet. Opciones:

1. **Railway:** https://railway.app
2. **Render:** https://render.com
3. **Heroku:** https://heroku.com
4. **DigitalOcean:** https://digitalocean.com
5. **AWS/GCP/Azure:** Para producción empresarial

## 📋 Checklist de Deploy

- [ ] Backend desplegado y accesible
- [ ] URL del backend configurada en variables de entorno
- [ ] CORS configurado en el backend para permitir el dominio del frontend
- [ ] Build local funciona correctamente: `npm run build`
- [ ] Variables de entorno configuradas en la plataforma
- [ ] Dominio configurado (opcional)
- [ ] SSL/HTTPS activo
- [ ] Pruebas de funcionalidad en producción

## 🐛 Solución de Problemas

### Error: "API URL not defined"

**Problema:** La variable `NEXT_PUBLIC_API_URL` no está configurada.

**Solución:** Agrega la variable de entorno en la plataforma de deploy.

### Error: "CORS policy"

**Problema:** El backend no permite requests desde el dominio del frontend.

**Solución:** Configura CORS en el backend para permitir tu dominio:
```typescript
// backend/src/main.ts
app.enableCors({
  origin: ['https://tu-backoffice.vercel.app'],
  credentials: true,
});
```

### Error: "Build failed"

**Problema:** El build falla en producción.

**Solución:**
1. Verifica que el build funciona localmente: `npm run build`
2. Revisa los logs de build en la plataforma
3. Verifica que todas las dependencias estén en `package.json`

## 🔗 URLs de Ejemplo

Después del deploy, tendrás URLs como:

- **Vercel:** `https://beautystyle-backoffice.vercel.app`
- **GitHub Pages:** `https://alexis910505.github.io/beautystyle-backoffice`
- **Netlify:** `https://beautystyle-backoffice.netlify.app`

## 📚 Recursos

- [Vercel Documentation](https://vercel.com/docs)
- [Next.js Deployment](https://nextjs.org/docs/deployment)
- [GitHub Pages](https://pages.github.com)
- [Netlify Documentation](https://docs.netlify.com)

## 🎯 Recomendación

Para producción, **recomiendo Vercel** porque:
- Es la plataforma oficial de Next.js
- Configuración más simple
- Mejor rendimiento
- Deploy automático desde GitHub
- SSL gratuito
- CDN global
