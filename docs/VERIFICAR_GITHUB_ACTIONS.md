# ✅ Verificar GitHub Actions - Despliegue Automático

## 🔍 Verificar Estado del Workflow

### Paso 1: Ver Ejecuciones del Workflow

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
2. Busca el workflow **"Deploy Backend"**
3. Verifica las últimas ejecuciones:
   - ✅ **Verde** = Ejecutado exitosamente
   - 🟡 **Amarillo** = En progreso
   - ❌ **Rojo** = Falló
   - ⚪ **Gris** = No ejecutado (secrets no configurados)

### Paso 2: Verificar si se Ejecutó el Último Push

El workflow se ejecuta automáticamente cuando:
- ✅ Haces push a la rama `main`
- ✅ Cambias archivos en `backend/**`
- ✅ Cambias el workflow `.github/workflows/deploy-backend.yml`

**Verifica:**
- ¿Se ejecutó el workflow después de tu último push?
- ¿Qué jobs se ejecutaron? (deploy-railway, deploy-render, o build-only)

## 🔑 Verificar Secrets Configurados

### Paso 1: Ir a Configuración de Secrets

1. Ve a: **https://github.com/Alexis910505/beautystyle/settings/secrets/actions**
2. Verifica si tienes estos secrets configurados:

**Para Railway:**
- `RAILWAY_TOKEN`
- `RAILWAY_SERVICE_ID`

**Para Render:**
- `RENDER_SERVICE_ID`
- `RENDER_API_KEY`

### Paso 2: Interpretar el Estado

**Si tienes los secrets configurados:**
- ✅ El workflow debería ejecutar `deploy-railway` o `deploy-render`
- ✅ El despliegue debería ser automático

**Si NO tienes los secrets configurados:**
- ⚠️ El workflow ejecutará solo `build-only` (solo verifica que compile)
- ⚠️ NO se desplegará automáticamente
- ⚠️ Necesitas desplegar manualmente

## 📋 Qué Buscar en el Workflow

### Si se Ejecutó Correctamente

Deberías ver algo como:

```
✅ Deploy Backend #123
  ✅ deploy-railway (o deploy-render)
    ✅ Checkout code
    ✅ Setup Node.js
    ✅ Install Railway CLI
    ✅ Deploy to Railway
```

### Si NO se Ejecutó el Deploy

Deberías ver:

```
⚠️ Deploy Backend #123
  ✅ build-only
    ✅ Checkout code
    ✅ Setup Node.js
    ✅ Install dependencies
    ✅ Build (verificación)
    ℹ️ Nota sobre deploy
```

**Esto significa:** El build es exitoso, pero el deploy no se ejecutó porque faltan secrets.

## 🔧 Configurar Secrets (Si Faltan)

### Para Railway

1. **Obtener Railway Token:**
   ```bash
   # Instalar Railway CLI
   npm i -g @railway/cli
   
   # Login
   railway login
   
   # Obtener token
   railway whoami
   ```

2. **Obtener Service ID:**
   - Ve a tu proyecto en Railway
   - Selecciona el servicio
   - Ve a Settings > General
   - Copia el "Service ID"

3. **Agregar Secrets en GitHub:**
   - Ve a: https://github.com/Alexis910505/beautystyle/settings/secrets/actions
   - Click en "New repository secret"
   - Agrega:
     - Name: `RAILWAY_TOKEN` → Value: (tu token)
     - Name: `RAILWAY_SERVICE_ID` → Value: (tu service ID)

### Para Render

1. **Obtener API Key:**
   - Ve a: https://dashboard.render.com/account/api-keys
   - Click en "Create API Key"
   - Copia el key generado

2. **Obtener Service ID:**
   - Ve a tu servicio en Render
   - En la URL verás: `https://dashboard.render.com/web/[SERVICE_ID]`
   - Copia el SERVICE_ID

3. **Agregar Secrets en GitHub:**
   - Ve a: https://github.com/Alexis910505/beautystyle/settings/secrets/actions
   - Click en "New repository secret"
   - Agrega:
     - Name: `RENDER_API_KEY` → Value: (tu API key)
     - Name: `RENDER_SERVICE_ID` → Value: (tu service ID)

## 🚀 Trigger Manual del Workflow

Si los secrets están configurados pero el workflow no se ejecutó automáticamente:

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
2. Selecciona **"Deploy Backend"**
3. Click en **"Run workflow"** (botón arriba a la derecha)
4. Selecciona la rama **`main`**
5. Click en **"Run workflow"**

## ✅ Verificar que el Despliegue Funcionó

Después de que el workflow se ejecute:

1. **Verifica los logs del workflow:**
   - Click en la ejecución
   - Revisa los logs de cada step
   - Busca errores

2. **Verifica en Railway/Render:**
   - Ve a tu dashboard
   - Verifica que el servicio se haya actualizado
   - Revisa los logs del servicio

3. **Prueba el endpoint:**
   - Haz login en tu aplicación
   - Verifica que veas los servicios (incluyendo los globales)

## 🆘 Problemas Comunes

### Problema 1: Workflow no se ejecuta

**Solución:**
- Verifica que estés haciendo push a `main`
- Verifica que los cambios sean en `backend/**`
- Verifica que el workflow esté en `.github/workflows/deploy-backend.yml`

### Problema 2: Workflow ejecuta pero falla

**Solución:**
- Revisa los logs del workflow
- Verifica que los secrets sean correctos
- Verifica que el Service ID sea válido

### Problema 3: Build-only se ejecuta en lugar de deploy

**Solución:**
- Faltan secrets configurados
- Agrega los secrets necesarios (ver arriba)

## 📋 Resumen

**Para verificar si GitHub Actions está funcionando:**

1. ✅ Ve a: https://github.com/Alexis910505/beautystyle/actions
2. ✅ Busca "Deploy Backend"
3. ✅ Verifica si se ejecutó después de tu último push
4. ✅ Verifica qué jobs se ejecutaron (deploy o build-only)
5. ✅ Si solo se ejecutó build-only, configura los secrets

**Si los secrets están configurados:**
- ✅ El despliegue debería ser automático
- ✅ Solo necesitas hacer push a `main`

**Si los secrets NO están configurados:**
- ⚠️ Necesitas desplegar manualmente
- ⚠️ O configurar los secrets para habilitar despliegue automático
