# ✅ Probar el Workflow de Vercel - Después de Configurar Secrets

## 🧪 Paso 1: Verificar que los Secrets Estén Configurados

1. Ve a: **https://github.com/Alexis910505/beautystyle/settings/secrets/actions**
2. Verifica que veas estos 3 secrets (mínimo):
   - ✅ `VERCEL_ORG_ID`
   - ✅ `VERCEL_PROJECT_ID`
   - ✅ `VERCEL_TOKEN`
   - ⚠️ `NEXT_PUBLIC_API_URL` (opcional pero recomendado)

## 🚀 Paso 2: Ejecutar el Workflow Manualmente

### Opción A: Trigger Manual (Recomendado para Probar)

1. Ve a: **https://github.com/Alexis910505/beautystyle/actions**
2. En el menú lateral izquierdo, busca **"Deploy Backoffice to Vercel"**
3. Click en **"Deploy Backoffice to Vercel"**
4. Arriba a la derecha, verás un botón **"Run workflow"**
5. Click en **"Run workflow"**
6. Selecciona la rama **`main`** (debería estar seleccionada por defecto)
7. Click en el botón verde **"Run workflow"**

### Opción B: Push de Prueba

Si prefieres probar con un push real:

```bash
cd C:\Proyectos\rosy
# Hacer un pequeño cambio
echo "# Test deployment" >> backoffice/README.md
git add backoffice/README.md
git commit -m "test: trigger vercel deployment"
git push origin main
```

## 👀 Paso 3: Verificar la Ejecución

1. Después de hacer click en "Run workflow", verás una nueva ejecución aparecer
2. Click en la ejecución (debería aparecer como "queued" o "in progress")
3. Verifica que veas el job **"deploy"** (no solo "build-only")

### ✅ Si Todo Está Bien

Deberías ver algo como:

```
✅ Deploy Backoffice to Vercel #123
  ✅ deploy
    ✅ Checkout code
    ✅ Setup Node.js
    ✅ Install dependencies
    ✅ Build
    ✅ Deploy to Vercel
```

### ⚠️ Si Solo Ves "build-only"

Significa que los secrets no están configurados correctamente:

- Verifica que los nombres sean exactos: `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`, `VERCEL_TOKEN`
- Verifica que no haya espacios extra
- Verifica que los valores no estén vacíos

## 📊 Paso 4: Verificar en Vercel

1. Ve a: **https://vercel.com/alexis910505s-projects/beautystyle**
2. Ve a la pestaña **"Deployments"**
3. Deberías ver un nuevo deployment creado por GitHub Actions
4. El deployment debería tener:
   - **Source:** GitHub (con el commit hash)
   - **Status:** "Ready" o "Building"
   - **Created:** Hace unos minutos

## ✅ Paso 5: Verificar que la App Funcione

1. En Vercel, cuando el deployment esté "Ready", haz click en la URL
2. O ve directamente a: `https://beautystyle.vercel.app` (o tu dominio)
3. Deberías ver:
   - La página de login, O
   - Redirección a `/login`, O
   - El dashboard (si ya estás autenticado)

## 🆘 Si Hay Problemas

### Problema 1: "Workflow no se ejecuta"

**Solución:**
- Verifica que estés en la rama `main`
- Verifica que el workflow esté en `.github/workflows/deploy-backoffice.yml`
- Intenta hacer trigger manual

### Problema 2: "Deploy to Vercel falla"

**Revisa los logs:**
1. Click en la ejecución del workflow
2. Click en el job "deploy"
3. Click en "Deploy to Vercel"
4. Revisa los errores

**Errores comunes:**
- **"Invalid token"** → Regenera el token en Vercel
- **"Project not found"** → Verifica `VERCEL_PROJECT_ID`
- **"Org not found"** → Verifica `VERCEL_ORG_ID`

### Problema 3: "Build falla"

**Revisa los logs:**
1. Click en "Build" en los logs
2. Busca errores de compilación
3. Verifica que `NEXT_PUBLIC_API_URL` esté configurada si es necesaria

## 📋 Checklist Final

- [ ] Secrets configurados en GitHub
- [ ] Workflow se ejecuta (trigger manual o push)
- [ ] Job "deploy" se ejecuta (no solo "build-only")
- [ ] Todos los steps son exitosos (verde)
- [ ] Deployment aparece en Vercel
- [ ] Deployment está en estado "Ready"
- [ ] La aplicación funciona en producción

## 🎯 Próximos Pasos

Una vez que todo funcione:

1. **Despliegue automático:** Cada push a `main` con cambios en `backoffice/**` desplegará automáticamente
2. **No necesitas desplegar manualmente:** GitHub Actions lo hará por ti
3. **Monitoreo:** Puedes ver todos los deployments en Vercel Dashboard

## 🔗 Enlaces Útiles

- **GitHub Actions:** https://github.com/Alexis910505/beautystyle/actions
- **Secrets:** https://github.com/Alexis910505/beautystyle/settings/secrets/actions
- **Vercel Dashboard:** https://vercel.com/alexis910505s-projects/beautystyle
- **Deployments:** https://vercel.com/alexis910505s-projects/beautystyle/deployments
