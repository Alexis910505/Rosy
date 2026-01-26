# ⚠️ Vercel está usando rama `master` en lugar de `main`

## 🔴 Problema Detectado

En los logs de Vercel aparece:
```
Cloning github.com/Alexis910505/beautystyle (Branch: master, Commit: fb8621c)
```

Esto significa que Vercel está usando la rama `master` en lugar de `main`.

## ✅ Solución

### Opción 1: Cambiar rama en Vercel (Recomendado)

1. **Ve a tu proyecto en Vercel:**
   - https://vercel.com/dashboard
   - Selecciona tu proyecto

2. **Ve a Settings:**
   - Click en **Settings** (⚙️)

3. **Ve a Git:**
   - Busca la sección **"Git"** o **"Production Branch"**

4. **Cambia la rama:**
   - **Production Branch:** Cambia de `master` a `main`
   - **Preview Branches:** Puedes dejar `main` o agregar otras

5. **Guarda los cambios**

6. **Redeploy:**
   - Ve a **Deployments**
   - Click en los **3 puntos** (⋯) del último deployment
   - Selecciona **"Redeploy"**

### Opción 2: Verificar rama en GitHub

1. **Ve a tu repositorio en GitHub:**
   - https://github.com/Alexis910505/beautystyle

2. **Verifica la rama por defecto:**
   - Click en el dropdown de ramas (arriba a la izquierda)
   - Debería mostrar `main` como rama actual

3. **Si muestra `master`:**
   - Ve a **Settings** del repositorio
   - **Branches** > **Default branch**
   - Cambia a `main`
   - Confirma el cambio

4. **Después de cambiar en GitHub:**
   - Vercel debería detectar el cambio automáticamente
   - O puedes hacer un redeploy manual

## 🔍 Verificar

Después de cambiar, en el próximo deployment deberías ver:
```
Cloning github.com/Alexis910505/beautystyle (Branch: main, Commit: ...)
```

## 📚 Más Información

- [CAMBIAR_RAMA_DEFAULT.md](./CAMBIAR_RAMA_DEFAULT.md) - Cómo cambiar la rama por defecto en GitHub
- [VERCEL_CONFIGURACION_DIFERENTE.md](./VERCEL_CONFIGURACION_DIFERENTE.md) - Otros problemas de configuración
