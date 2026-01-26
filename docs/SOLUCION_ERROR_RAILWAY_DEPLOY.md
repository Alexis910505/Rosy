# 🔧 Solución: Error en Deploy a Railway

## 🔴 Error

```
Deploy to Railway
Process completed with exit code 1.
```

Este error ocurre cuando el step "Deploy to Railway" falla.

## 🔍 Causas Comunes

### 1. Secrets No Configurados

**Síntoma:** El deploy falla inmediatamente con error de autenticación

**Solución:**
- Verifica que los secrets estén configurados en GitHub:
  - `RAILWAY_TOKEN`
  - `RAILWAY_SERVICE_ID`

### 2. Token de Railway Inválido o Expirado

**Síntoma:** Error de autenticación o "Invalid token"

**Solución:**
1. Ve a: https://railway.app/account/tokens
2. Genera un nuevo token
3. Actualiza el secret `RAILWAY_TOKEN` en GitHub

### 3. Service ID Incorrecto

**Síntoma:** Error de "Service not found" o "Invalid service ID"

**Solución:**
1. Ve a tu proyecto en Railway: https://railway.app
2. Selecciona el servicio de backend
3. Ve a Settings > General
4. Busca "Service ID" o copia el ID de la URL
5. Actualiza el secret `RAILWAY_SERVICE_ID` en GitHub

### 4. Problema con Railway CLI

**Síntoma:** Error al ejecutar comandos de Railway CLI

**Solución:**
- Verifica que el token tenga permisos suficientes
- Verifica que el Service ID sea correcto

## 🔧 Solución Paso a Paso

### Paso 1: Ver los Logs Completos

1. Ve a: https://github.com/Alexis910505/beautystyle/actions
2. Click en la ejecución que falló
3. Click en el job "Deploy to Railway"
4. Click en "Deploy to Railway"
5. Revisa los logs completos para ver el error específico

**Busca mensajes como:**
- `"Error: Invalid token"` → Token inválido
- `"Error: Service not found"` → Service ID incorrecto
- `"Error: Unauthorized"` → Token sin permisos
- `"Error: Authentication failed"` → Problema de autenticación

### Paso 2: Verificar Secrets

1. Ve a: https://github.com/Alexis910505/beautystyle/settings/secrets/actions
2. Verifica que tengas:
   - ✅ `RAILWAY_TOKEN`
   - ✅ `RAILWAY_SERVICE_ID`

### Paso 3: Obtener/Regenerar Railway Token

1. Ve a: https://railway.app/account/tokens
2. Si ya tienes un token:
   - Puedes usar el existente (si lo recuerdas)
   - O generar uno nuevo y actualizar el secret

3. Click en "Create Token" o "New Token"
4. Dale un nombre: `GitHub Actions`
5. Copia el token
6. Actualiza el secret `RAILWAY_TOKEN` en GitHub

### Paso 4: Obtener Service ID

1. Ve a tu proyecto en Railway: https://railway.app
2. Selecciona el servicio de backend
3. Ve a Settings > General
4. Busca "Service ID" o "Service Name"
5. O copia el ID de la URL (si aparece)
6. Actualiza el secret `RAILWAY_SERVICE_ID` en GitHub

**Alternativa con Railway CLI:**
```bash
# Instalar Railway CLI
npm i -g @railway/cli

# Login
railway login

# Listar servicios
railway list

# Ver detalles del servicio
railway status
```

### Paso 5: Probar de Nuevo

1. Ve a: https://github.com/Alexis910505/beautystyle/actions/workflows/deploy-backend.yml
2. Click en "Run workflow"
3. Selecciona la rama `main`
4. Click en "Run workflow"
5. Espera a que se ejecute
6. Revisa los logs si falla

## 📋 Checklist de Verificación

- [ ] Secrets configurados en GitHub:
  - [ ] `RAILWAY_TOKEN`
  - [ ] `RAILWAY_SERVICE_ID`
- [ ] `RAILWAY_TOKEN` es válido (no expirado)
- [ ] `RAILWAY_SERVICE_ID` es correcto (verificar en Railway Settings)
- [ ] Los logs muestran el error específico
- [ ] Se probó regenerar el token

## 🆘 Si Aún Falla

### Ver los Logs Detallados

Los logs deberían mostrar el error específico. Busca mensajes como:

- `"Error: Invalid token"` → Token inválido, regenerar
- `"Error: Service not found"` → Service ID incorrecto, verificar en Railway
- `"Error: Unauthorized"` → Token sin permisos, verificar permisos del token
- `"Error: Authentication failed"` → Problema de autenticación, regenerar token

### Alternativa: Desplegar Manualmente

Si GitHub Actions sigue fallando, puedes desplegar manualmente desde Railway:

1. Ve a tu proyecto en Railway: https://railway.app
2. Railway debería detectar automáticamente los pushes a `main` si está conectado a GitHub
3. O haz click en "Deploy" > "Deploy latest commit"

### Verificar Configuración en Railway

1. Ve a tu proyecto en Railway
2. Verifica que:
   - El repositorio esté conectado (si usas GitHub)
   - El "Root Directory" sea `backend` (si aplica)
   - Las variables de entorno estén configuradas

## 🔗 Enlaces Útiles

- **GitHub Actions:** https://github.com/Alexis910505/beautystyle/actions
- **Secrets:** https://github.com/Alexis910505/beautystyle/settings/secrets/actions
- **Railway Tokens:** https://railway.app/account/tokens
- **Railway Dashboard:** https://railway.app

## 📝 Nota

El error `Process completed with exit code 1` es genérico. Para encontrar la causa real, necesitas revisar los logs completos del step "Deploy to Railway" en GitHub Actions.

## 💡 Tip

Si no estás usando Railway, puedes:
1. **Desactivar el job:** Comentar o remover el job `deploy-railway` del workflow
2. **O configurar los secrets:** Si planeas usar Railway, configura los secrets correctamente
