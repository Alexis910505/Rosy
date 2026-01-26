# 🔄 Cambiar Rama por Defecto de `master` a `main`

## 🎯 Objetivo

Cambiar la rama por defecto del repositorio de GitHub de `master` a `main`.

## ✅ Método 1: Desde GitHub (Recomendado)

### Paso 1: Ir a Settings del Repositorio

1. Ve a tu repositorio en GitHub:
   - https://github.com/Alexis910505/beautystyle

2. Click en **"Settings"** (arriba a la derecha, junto a "Code")

### Paso 2: Ir a Branches

1. En el menú lateral izquierdo, busca **"Branches"**
2. Click en **"Branches"**

### Paso 3: Cambiar Default Branch

1. Verás una sección **"Default branch"**
2. Verás que dice: `master` (o similar)
3. Click en el ícono de **intercambio** (🔄) o en **"Switch to another branch"**

4. Selecciona **`main`** de la lista desplegable

5. Click en **"Update"**

6. GitHub te pedirá confirmación:
   - Lee el mensaje de advertencia
   - Escribe el nombre de la rama actual (`master`) para confirmar
   - Click en **"I understand, update the default branch"**

### Paso 4: (Opcional) Eliminar rama `master`

**⚠️ IMPORTANTE:** Solo haz esto si estás seguro de que `main` tiene todo el código que necesitas.

1. Después de cambiar la rama por defecto, vuelve a la página principal del repositorio
2. Click en el dropdown de ramas (arriba a la izquierda)
3. Busca la rama `master`
4. Click en **"View all branches"**
5. Encuentra `master` en la lista
6. Click en el ícono de **papelera** (🗑️) junto a `master`
7. Confirma la eliminación

**NOTA:** Si tienes colaboradores, avísales antes de eliminar `master`.

## ✅ Método 2: Desde la Línea de Comandos

Si prefieres hacerlo desde Git:

### Paso 1: Verificar ramas locales

```bash
git branch -a
```

### Paso 2: Cambiar a main localmente

```bash
git checkout main
```

### Paso 3: Push de main a GitHub

```bash
git push origin main
```

### Paso 4: Cambiar default branch en GitHub

Sigue el **Método 1** (desde GitHub) para cambiar la rama por defecto.

## 🔍 Verificar el Cambio

1. Ve a tu repositorio en GitHub
2. El dropdown de ramas debería mostrar `main` como rama actual
3. La URL debería ser: `https://github.com/Alexis910505/beautystyle/tree/main`

## ⚠️ Después de Cambiar

### Actualizar Vercel

1. Ve a Vercel Dashboard
2. Settings de tu proyecto
3. Busca **"Production Branch"**
4. Cambia de `master` a `main`
5. Guarda y redeploy

### Actualizar Colaboradores

Si tienes colaboradores, deben:

```bash
# Actualizar su rama local
git fetch origin
git checkout main
git branch -u origin/main main

# (Opcional) Eliminar rama master local
git branch -d master
```

## 📚 Más Información

- [VERCEL_RAMA_MASTER.md](./VERCEL_RAMA_MASTER.md) - Cambiar rama en Vercel
- [CONFIGURACION_GIT.md](./CONFIGURACION_GIT.md) - Configuración profesional de Git
