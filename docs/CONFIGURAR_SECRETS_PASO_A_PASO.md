# 🔑 Configurar Secrets en GitHub - Paso a Paso Visual

## 📋 Lo que Verás en GitHub

Cuando haces click en **"New repository secret"**, verás un formulario con **2 campos**:

1. **Name** - El nombre del secret
2. **Secret** - El valor del secret (no "Value")

## ✅ Paso a Paso: Agregar cada Secret

### Secret 1: VERCEL_ORG_ID

1. Click en **"New repository secret"**
2. En el campo **"Name"**:
   - Escribe: `VERCEL_ORG_ID`
3. En el campo **"Secret"**:
   - Escribe: `alexis910505s-projects`
4. Click en **"Add secret"** (botón verde abajo)

### Secret 2: VERCEL_PROJECT_ID

1. Click en **"New repository secret"** (otra vez)
2. En el campo **"Name"**:
   - Escribe: `VERCEL_PROJECT_ID`
3. En el campo **"Secret"**:
   - Escribe: `beautystyle`
   - ⚠️ **Nota:** Si en Vercel Settings ves un ID único (ej: `prj_xxxxx`), usa ese en su lugar
4. Click en **"Add secret"**

### Secret 3: VERCEL_TOKEN

**Primero, obtén el token:**

1. Ve a: **https://vercel.com/account/tokens**
2. Click en **"Create Token"**
3. Nombre: `GitHub Actions`
4. Scope: **"Full Account"** (o el que necesites)
5. Click en **"Create Token"**
6. ⚠️ **Copia el token inmediatamente** (solo se muestra una vez)

**Luego, agrégalo en GitHub:**

1. Click en **"New repository secret"**
2. En el campo **"Name"**:
   - Escribe: `VERCEL_TOKEN`
3. En el campo **"Secret"**:
   - Pega el token que copiaste
4. Click en **"Add secret"**

### Secret 4: NEXT_PUBLIC_API_URL (Opcional)

1. Click en **"New repository secret"**
2. En el campo **"Name"**:
   - Escribe: `NEXT_PUBLIC_API_URL`
3. En el campo **"Secret"**:
   - Escribe la URL de tu backend, por ejemplo:
     - `https://tu-backend.railway.app/v1`
     - `https://tu-backend.onrender.com/v1`
     - `https://tu-url.ngrok-free.dev/v1`
4. Click en **"Add secret"**

## ✅ Verificar que Estén Configurados

Después de agregar todos los secrets, deberías ver una lista con:

- ✅ `VERCEL_ORG_ID`
- ✅ `VERCEL_PROJECT_ID`
- ✅ `VERCEL_TOKEN`
- ✅ `NEXT_PUBLIC_API_URL` (si lo agregaste)

## 🧪 Probar que Funciona

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
2. Selecciona **"Deploy Backoffice to Vercel"**
3. Click en **"Run workflow"** (botón arriba a la derecha)
4. Selecciona la rama **`main`**
5. Click en **"Run workflow"** (botón verde)
6. Espera unos segundos
7. Click en la ejecución que aparece
8. Verifica que el job **"deploy"** se ejecute (no solo "build-only")

## 📋 Resumen de Valores

| Name | Secret |
|------|--------|
| `VERCEL_ORG_ID` | `alexis910505s-projects` |
| `VERCEL_PROJECT_ID` | `beautystyle` |
| `VERCEL_TOKEN` | (generar en https://vercel.com/account/tokens) |
| `NEXT_PUBLIC_API_URL` | (URL de tu backend, opcional) |

## 🆘 Si Algo Sale Mal

### "Workflow ejecuta pero solo build-only"

**Causa:** Los secrets no están configurados o los nombres son incorrectos

**Solución:**
- Verifica que los nombres sean **exactos**: `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`, `VERCEL_TOKEN`
- Verifica que no haya espacios extra
- Verifica que los valores no estén vacíos

### "Deploy to Vercel falla"

**Causa:** Token inválido o Project ID incorrecto

**Solución:**
- Genera un nuevo token en Vercel
- Verifica el Project ID en: https://vercel.com/alexis910505s-projects/beautystyle/settings/general
- Actualiza los secrets en GitHub

## 🔗 Enlaces Útiles

- **Secrets en GitHub:** https://github.com/Alexis910505/beautystyle/settings/secrets/actions
- **Crear Token Vercel:** https://vercel.com/account/tokens
- **Settings del Proyecto:** https://vercel.com/alexis910505s-projects/beautystyle/settings/general
- **GitHub Actions:** https://github.com/Alexis910505/beautystyle/actions
