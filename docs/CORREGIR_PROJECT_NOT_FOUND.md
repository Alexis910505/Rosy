# 🔧 Solución: Error "Project not found" en Vercel

## 🔴 Error

```
Error! Project not found ({"VERCEL_PROJECT_ID":"***","VERCEL_ORG_ID":"***"})
```

Este error significa que Vercel no puede encontrar el proyecto con los valores que proporcionaste.

## 🔍 Causas

1. **VERCEL_PROJECT_ID incorrecto** - El Project ID no coincide con el proyecto en Vercel
2. **VERCEL_ORG_ID incorrecto** - El Org ID no coincide con tu organización en Vercel
3. **Proyecto eliminado o renombrado** - El proyecto ya no existe con ese nombre/ID

## ✅ Solución Paso a Paso

### Paso 1: Verificar el Project ID Correcto

1. Ve a tu proyecto en Vercel: **https://vercel.com/alexis910505s-projects/beautystyle**
2. Ve a **Settings** > **General**
3. Busca la sección **"Project ID"** o **"Project Name"**
4. **Copia el valor exacto** que aparece ahí

**Nota:** El Project ID puede ser:
- El nombre del proyecto (ej: `beautystyle`)
- O un ID único (ej: `prj_xxxxxxxxxxxxx`)

### Paso 2: Verificar el Org ID Correcto

1. Mira la URL de tu proyecto: `https://vercel.com/alexis910505s-projects/beautystyle`
2. El Org ID es la parte después de `/` y antes del nombre del proyecto
3. En este caso: `alexis910505s-projects`

**O también:**
1. Ve a: **https://vercel.com/[tu-usuario]/settings**
2. El Org ID es tu username o el nombre de tu equipo

### Paso 3: Actualizar los Secrets en GitHub

1. Ve a: **https://github.com/Alexis910505/beautystyle/settings/secrets/actions**
2. Busca el secret **`VERCEL_PROJECT_ID`**
3. Click en el ícono de editar (lápiz) o elimínalo y créalo de nuevo
4. Actualiza el valor con el Project ID correcto que copiaste en el Paso 1
5. Haz lo mismo con **`VERCEL_ORG_ID`** si es necesario

### Paso 4: Probar de Nuevo

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions/workflows/deploy-backoffice.yml**
2. Click en **"Run workflow"**
3. Selecciona la rama **`main`**
4. Click en **"Run workflow"**
5. Espera a que se ejecute
6. Verifica que el deploy sea exitoso

## 🔍 Alternativa: Obtener Project ID con Vercel CLI

Si no puedes encontrar el Project ID en el dashboard:

```bash
# Instalar Vercel CLI
npm i -g vercel

# Login
vercel login

# Ir al directorio del backoffice
cd backoffice

# Link el proyecto (te mostrará el Project ID)
vercel link
```

Esto te mostrará el Project ID correcto.

## 📋 Valores Actuales vs Correctos

**Valores que tienes configurados:**
- `VERCEL_ORG_ID` = `alexis910505s-projects` ✅ (probablemente correcto)
- `VERCEL_PROJECT_ID` = `beautystyle` ⚠️ (puede ser incorrecto)

**Qué verificar:**
1. ¿El Project ID es realmente `beautystyle`?
2. ¿O es un ID único como `prj_xxxxx`?
3. ¿El nombre del proyecto en Vercel es exactamente `beautystyle`?

## 🆘 Si Aún No Funciona

### Opción 1: Verificar que el Proyecto Exista

1. Ve a: **https://vercel.com/alexis910505s-projects**
2. Verifica que el proyecto `beautystyle` exista
3. Si no existe, créalo o verifica el nombre correcto

### Opción 2: Recrear el Proyecto en Vercel

Si el proyecto no existe o fue eliminado:

1. Ve a: **https://vercel.com/new**
2. Importa el repositorio `Alexis910505/beautystyle`
3. Configura:
   - **Root Directory:** `backoffice`
   - **Framework:** Next.js
   - **Production Branch:** `main`
4. Copia el nuevo Project ID
5. Actualiza el secret en GitHub

### Opción 3: Usar el Nombre del Proyecto en lugar del ID

Algunas veces Vercel acepta el nombre del proyecto en lugar del ID:

1. Prueba usar el nombre exacto del proyecto como aparece en Vercel
2. Actualiza `VERCEL_PROJECT_ID` con ese nombre

## 📋 Checklist

- [ ] Verificado Project ID en Vercel Settings
- [ ] Verificado Org ID en la URL o Settings
- [ ] Actualizado `VERCEL_PROJECT_ID` en GitHub
- [ ] Actualizado `VERCEL_ORG_ID` en GitHub (si es necesario)
- [ ] Probado el workflow de nuevo
- [ ] Verificado que el deploy sea exitoso

## 🔗 Enlaces Útiles

- **Vercel Dashboard:** https://vercel.com/alexis910505s-projects/beautystyle
- **Vercel Settings:** https://vercel.com/alexis910505s-projects/beautystyle/settings/general
- **GitHub Secrets:** https://github.com/Alexis910505/beautystyle/settings/secrets/actions
- **GitHub Actions:** https://github.com/Alexis910505/beautystyle/actions

## 💡 Tip

El Project ID puede ser diferente al nombre del proyecto. Siempre verifica en Vercel Settings > General para obtener el valor exacto.
