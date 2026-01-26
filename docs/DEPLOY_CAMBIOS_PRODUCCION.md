# 🚀 Desplegar Cambios a Producción

## ✅ Cambios Realizados

Se corrigió el problema donde los servicios globales (`business_id = NULL`) no se mostraban. Los cambios ya están en GitHub (rama `main`).

## 🔄 Despliegue Automático (GitHub Actions)

Si tienes configurados los secrets en GitHub, el despliegue se ejecutará automáticamente cuando hagas push a `main`.

### Verificar Estado del Workflow

1. Ve a: https://github.com/Alexis910505/beautystyle/actions
2. Busca el workflow "Deploy Backend"
3. Verifica que se esté ejecutando o que haya completado exitosamente

### Secrets Requeridos

Para Railway:
- `RAILWAY_TOKEN`
- `RAILWAY_SERVICE_ID`

Para Render:
- `RENDER_SERVICE_ID`
- `RENDER_API_KEY`

**Configurar secrets:**
1. Ve a: https://github.com/Alexis910505/beautystyle/settings/secrets/actions
2. Agrega los secrets necesarios

## 🔧 Despliegue Manual

Si no tienes GitHub Actions configurado, puedes desplegar manualmente:

### Opción 1: Railway

```bash
# Instalar Railway CLI
npm i -g @railway/cli

# Login
railway login

# Navegar al directorio del backend
cd backend

# Desplegar
railway up
```

### Opción 2: Render

1. Ve a tu dashboard de Render: https://dashboard.render.com
2. Selecciona tu servicio de backend
3. Ve a "Manual Deploy"
4. Haz clic en "Deploy latest commit"

### Opción 3: Trigger Manual del Workflow

1. Ve a: https://github.com/Alexis910505/beautystyle/actions
2. Selecciona "Deploy Backend"
3. Haz clic en "Run workflow"
4. Selecciona la rama `main`
5. Haz clic en "Run workflow"

## ✅ Verificar Despliegue

Después del despliegue, verifica que los cambios estén aplicados:

1. **Haz login** en tu aplicación
2. **Obtén servicios:**
   ```
   GET https://tu-backend-url.com/v1/services
   Authorization: Bearer [tu-token]
   ```
3. **Deberías ver:**
   - Servicios de tu business
   - Servicios globales (con `business_id = NULL`)

## 🔍 Verificar Logs

### Railway
```bash
railway logs
```

### Render
1. Ve a tu dashboard de Render
2. Selecciona tu servicio
3. Ve a la pestaña "Logs"

## 📋 Resumen

**Estado actual:**
- ✅ Cambios aplicados en código
- ✅ Cambios subidos a GitHub (rama `main`)
- ⏳ Pendiente: Despliegue a producción

**Próximos pasos:**
1. Verificar que el workflow de GitHub Actions se ejecute automáticamente
2. O desplegar manualmente usando Railway/Render
3. Verificar que los cambios estén aplicados en producción

## 🆘 Si Hay Problemas

1. **Verifica los logs** del servicio en producción
2. **Verifica que el build sea exitoso** (sin errores de compilación)
3. **Verifica las variables de entorno** en producción
4. **Reinicia el servicio** si es necesario
