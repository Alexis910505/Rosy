# 🔀 Cambiar Rama por Defecto a Main

## ✅ Ya Configurado Localmente

El repositorio local ya está configurado para usar `main` como rama por defecto.

## 🔧 Configurar en GitHub

Para cambiar la rama por defecto en GitHub:

### Opción 1: Desde la Web (Recomendado)

1. Ve a tu repositorio en GitHub: https://github.com/Alexis910505/beautystyle
2. Click en **Settings** (Configuración)
3. En el menú lateral, click en **Branches**
4. En "Default branch", selecciona **main**
5. Click en **Update** y confirma

### Opción 2: Desde la Línea de Comandos

```bash
# Cambiar HEAD del remote a main
git remote set-head origin main

# O forzar el cambio (requiere permisos de admin)
git push origin main:master --force
```

## 📋 Verificar

```bash
# Ver rama actual
git branch

# Ver rama por defecto del remote
git remote show origin
```

## ✅ Resultado Esperado

Después de configurar, deberías ver:
- **Local:** `* main`
- **Remote HEAD branch:** `main`
