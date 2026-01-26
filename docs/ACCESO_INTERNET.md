# 🌐 Acceso desde Internet - Resumen Rápido

## 🎯 ¿Dónde Pueden Acceder a la Web desde Internet?

Actualmente, el backoffice solo está disponible **localmente**. Para que sea accesible desde internet, necesitas desplegarlo.

## 🚀 Opción Rápida: Vercel (Recomendado)

### Pasos Rápidos:

1. **Ve a:** https://vercel.com
2. **Inicia sesión** con GitHub
3. **Click en:** "Add New Project"
4. **Selecciona:** Tu repositorio `beautystyle`
5. **Configura:**
   - Root Directory: `backoffice`
   - Framework: Next.js
6. **Agrega variable de entorno:**
   - `NEXT_PUBLIC_API_URL` = `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
7. **Click en:** "Deploy"

### Resultado:

Obtendrás una URL pública como:
```
https://beautystyle-backoffice.vercel.app
```

**Esta URL es accesible desde cualquier lugar del mundo** 🌍

## 📋 Guía Completa

Ver la guía detallada paso a paso en:
- [backoffice/DEPLOY_VERCEL.md](../backoffice/DEPLOY_VERCEL.md)

## 🔗 URLs Actuales

### Backend (Ya accesible):
```
https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

### Backoffice (Solo local):
```
http://localhost:3000
```
⚠️ Solo accesible desde tu computadora

### Backoffice (Después de deploy en Vercel):
```
https://tu-proyecto.vercel.app
```
✅ Accesible desde cualquier lugar

## ⚡ Deploy en 5 Minutos

1. Ve a Vercel → Import Project
2. Selecciona tu repo
3. Root Directory: `backoffice`
4. Agrega: `NEXT_PUBLIC_API_URL`
5. Deploy

¡Listo! Tu web estará en internet.

## 📱 Compartir con Otros

Una vez desplegado, puedes compartir la URL de Vercel con:
- Clientes
- Colaboradores
- Cualquier persona

Todos podrán acceder desde sus navegadores sin instalar nada.

## 🔄 Actualizaciones Automáticas

Cada vez que hagas cambios y hagas `git push`:
- Vercel detectará los cambios
- Reconstruirá automáticamente
- La URL se actualizará con los nuevos cambios

## 📚 Más Opciones

- **GitHub Pages:** Gratis pero requiere export estático
- **Netlify:** Similar a Vercel
- **Railway:** También soporta Next.js

Ver [DEPLOY_BACKOFFICE.md](./DEPLOY_BACKOFFICE.md) para todas las opciones.
