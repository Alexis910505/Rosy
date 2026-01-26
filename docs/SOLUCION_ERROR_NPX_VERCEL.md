# 🔧 Solución: Error npx failed with exit code 1 en Vercel Deploy

## 🔴 Error

```
The process '/opt/hostedtoolcache/node/20.20.0/x64/bin/npx' failed with exit code 1
```

Este error ocurre cuando el step "Deploy to Vercel" falla.

## 🔍 Causas Comunes

### 1. Secrets No Configurados o Incorrectos

**Síntoma:** El deploy falla inmediatamente

**Solución:**
- Verifica que los secrets estén configurados en GitHub
- Verifica que los valores sean correctos:
  - `VERCEL_TOKEN` - Token válido de Vercel
  - `VERCEL_ORG_ID` - `alexis910505s-projects`
  - `VERCEL_PROJECT_ID` - `beautystyle` (o el ID correcto)

### 2. Token de Vercel Inválido o Expirado

**Síntoma:** Error de autenticación

**Solución:**
1. Ve a: https://vercel.com/account/tokens
2. Genera un nuevo token
3. Actualiza el secret `VERCEL_TOKEN` en GitHub

### 3. Project ID o Org ID Incorrectos

**Síntoma:** Error de "Project not found" o "Org not found"

**Solución:**
1. Verifica el Org ID en la URL de Vercel: `https://vercel.com/alexis910505s-projects/beautystyle`
   - Org ID: `alexis910505s-projects`
2. Verifica el Project ID en Vercel Settings:
   - Ve a: https://vercel.com/alexis910505s-projects/beautystyle/settings/general
   - Busca "Project ID" o "Project Name"
   - Usa ese valor para `VERCEL_PROJECT_ID`

### 4. Problema con la Acción de Vercel

**Síntoma:** Error inesperado en la acción

**Solución:**
- Verificar que la versión de la acción sea correcta
- Actualizar a la última versión si es necesario

## 🔧 Solución Paso a Paso

### Paso 1: Ver los Logs Completos

1. Ve a: https://github.com/Alexis910505/beautystyle/actions
2. Click en la ejecución que falló
3. Click en el job "deploy"
4. Click en "Deploy to Vercel"
5. Revisa los logs completos para ver el error específico

### Paso 2: Verificar Secrets

1. Ve a: https://github.com/Alexis910505/beautystyle/settings/secrets/actions
2. Verifica que tengas:
   - ✅ `VERCEL_TOKEN`
   - ✅ `VERCEL_ORG_ID`
   - ✅ `VERCEL_PROJECT_ID`

### Paso 3: Regenerar Token (Si es Necesario)

1. Ve a: https://vercel.com/account/tokens
2. Si ya tienes un token, puedes:
   - Usar el existente (si no lo recuerdas, genera uno nuevo)
   - O generar uno nuevo y actualizar el secret

3. Click en "Create Token"
4. Nombre: `GitHub Actions`
5. Scope: **"Full Account"**
6. Copia el token
7. Actualiza el secret `VERCEL_TOKEN` en GitHub

### Paso 4: Verificar Project ID

1. Ve a: https://vercel.com/alexis910505s-projects/beautystyle/settings/general
2. Busca "Project ID" o "Project Name"
3. Verifica que el secret `VERCEL_PROJECT_ID` tenga el valor correcto

### Paso 5: Probar de Nuevo

1. Ve a: https://github.com/Alexis910505/beautystyle/actions/workflows/deploy-backoffice.yml
2. Click en "Run workflow"
3. Selecciona la rama `main`
4. Click en "Run workflow"
5. Espera a que se ejecute
6. Revisa los logs si falla

## 📋 Checklist de Verificación

- [ ] Secrets configurados en GitHub
- [ ] `VERCEL_TOKEN` es válido (no expirado)
- [ ] `VERCEL_ORG_ID` = `alexis910505s-projects`
- [ ] `VERCEL_PROJECT_ID` es correcto (verificar en Vercel Settings)
- [ ] Los logs muestran el error específico
- [ ] Se probó regenerar el token

## 🆘 Si Aún Falla

### Ver los Logs Detallados

Los logs deberían mostrar el error específico. Busca mensajes como:

- `"Error: Invalid token"` → Token inválido
- `"Error: Project not found"` → Project ID incorrecto
- `"Error: Org not found"` → Org ID incorrecto
- `"Error: Unauthorized"` → Token sin permisos

### Alternativa: Desplegar Manualmente

Si GitHub Actions sigue fallando, puedes desplegar manualmente desde Vercel:

1. Ve a: https://vercel.com/alexis910505s-projects/beautystyle
2. Vercel debería detectar automáticamente los pushes a `main`
3. O haz click en "Deploy" > "Deploy latest commit"

## 🔗 Enlaces Útiles

- **GitHub Actions:** https://github.com/Alexis910505/beautystyle/actions
- **Secrets:** https://github.com/Alexis910505/beautystyle/settings/secrets/actions
- **Vercel Tokens:** https://vercel.com/account/tokens
- **Vercel Settings:** https://vercel.com/alexis910505s-projects/beautystyle/settings/general

## 📝 Nota

El error `npx failed with exit code 1` es genérico. Para encontrar la causa real, necesitas revisar los logs completos del step "Deploy to Vercel" en GitHub Actions.
