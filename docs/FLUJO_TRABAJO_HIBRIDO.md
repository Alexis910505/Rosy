# 🔄 Flujo de Trabajo Híbrido - Repositorio Padre + Subrepositorios

Esta guía explica cómo trabajar con el **repositorio padre** que contiene todo el código, mientras los **subrepositorios** se mantienen sincronizados automáticamente.

## 🎯 Arquitectura

```
beautystyle/                    # Repositorio PADRE (tú trabajas aquí)
├── backend/                    # Código completo del backend
├── backoffice/                  # Código completo del backoffice
├── mobile/                      # Código completo del mobile
└── scripts/                     # Scripts de sincronización

beautystyle-backend/            # Subrepositorio (colaboradores trabajan aquí)
beautystyle-backoffice/          # Subrepositorio (colaboradores trabajan aquí)
beautystyle-mobile/              # Subrepositorio (colaboradores trabajan aquí)
```

### Características:
- ✅ **Tú trabajas en el repositorio padre** con todo el código
- ✅ **Colaboradores trabajan en subrepositorios** independientes
- ✅ **Sincronización bidireccional** automática
- ✅ **Historial independiente** en cada subrepo
- ✅ **Un solo lugar** para ver todo el proyecto

## 🚀 Configuración Inicial

### Paso 1: Crear los Subrepositorios en GitHub

Crea 3 repositorios nuevos en GitHub:
1. `beautystyle-backend`
2. `beautystyle-backoffice`
3. `beautystyle-mobile`

### Paso 2: Inicializar Subrepositorios

```bash
# Desde el repositorio padre
cd backend
git init
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-backend.git
git add .
git commit -m "Initial commit: Backend NestJS"
git push -u origin main

# Repetir para backoffice y mobile
cd ../backoffice
git init
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-backoffice.git
git add .
git commit -m "Initial commit: Backoffice Next.js"
git push -u origin main

cd ../mobile
git init
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-mobile.git
git add .
git commit -m "Initial commit: Mobile Flutter"
git push -u origin main

cd .. # Volver a la raíz
```

## 📝 Flujo de Trabajo

### Escenario 1: Tú trabajas en el Repositorio Padre

Cuando trabajas en el repositorio padre y haces cambios:

```bash
# 1. Hacer cambios en cualquier carpeta (backend, backoffice, mobile)
# ... editar archivos ...

# 2. Commit en el repositorio padre
git add .
git commit -m "feat: nueva funcionalidad en backend"

# 3. Sincronizar cambios a los subrepositorios
# En Windows (PowerShell):
.\scripts\sync-to-subrepos.ps1 all

# En Linux/Mac:
./scripts/sync-to-subrepos.sh all

# O sincronizar solo uno:
.\scripts\sync-to-subrepos.ps1 backend
```

**¿Qué hace el script?**
- Detecta cambios en cada carpeta (backend, backoffice, mobile)
- Hace commit en cada subrepositorio
- Hace push a GitHub automáticamente

### Escenario 2: Colaboradores trabajan en Subrepositorios

Cuando un colaborador hace cambios en un subrepositorio:

```bash
# Colaborador trabaja en su subrepo
cd beautystyle-backend
git checkout -b feature/nueva-funcionalidad
# ... hacer cambios ...
git add .
git commit -m "feat: nueva funcionalidad"
git push origin feature/nueva-funcionalidad
```

**Para sincronizar al repositorio padre:**

```bash
# Desde el repositorio padre
# En Windows (PowerShell):
.\scripts\sync-from-subrepos.ps1 backend

# En Linux/Mac:
./scripts/sync-from-subrepos.sh backend
```

**¿Qué hace el script?**
- Hace pull de los cambios remotos del subrepo
- Actualiza la carpeta correspondiente en el padre
- Hace commit en el repositorio padre

## 🔄 Sincronización Automática con Git Hooks

Para automatizar la sincronización, puedes instalar git hooks:

### Instalar Hooks

```bash
# En Linux/Mac:
./scripts/install-git-hooks.sh

# En Windows (PowerShell):
.\scripts\install-git-hooks.ps1
```

**¿Qué hacen los hooks?**
- **post-commit**: Sincroniza automáticamente a los subrepositorios después de cada commit
- **pre-push**: Sincroniza automáticamente antes de hacer push al repositorio padre

**Nota**: Los hooks son opcionales. Puedes seguir usando los scripts manualmente si prefieres más control.

## 📋 Comandos Útiles

### Sincronizar Todo

```bash
# Sincronizar todos los cambios del padre a los subrepos
.\scripts\sync-to-subrepos.ps1 all

# Sincronizar cambios de los subrepos al padre
.\scripts\sync-from-subrepos.ps1 all
```

### Sincronizar Uno Específico

```bash
# Solo backend
.\scripts\sync-to-subrepos.ps1 backend
.\scripts\sync-from-subrepos.ps1 backend

# Solo backoffice
.\scripts\sync-to-subrepos.ps1 backoffice
.\scripts\sync-from-subrepos.ps1 backoffice

# Solo mobile
.\scripts\sync-to-subrepos.ps1 mobile
.\scripts\sync-from-subrepos.ps1 mobile
```

## 🎯 Casos de Uso Comunes

### Caso 1: Desarrollo Local en el Padre

```bash
# 1. Trabajas en el padre
cd beautystyle
git checkout -b feature/integracion-completa

# 2. Haces cambios en backend, backoffice y mobile
# ... editar archivos ...

# 3. Commit en el padre
git add .
git commit -m "feat: integración completa de funcionalidad"

# 4. Sincronizar a subrepos
.\scripts\sync-to-subrepos.ps1 all

# 5. Push del padre
git push origin feature/integracion-completa
```

### Caso 2: Colaborador Hace Cambios

```bash
# Colaborador en subrepo
cd beautystyle-backend
git pull origin main
git checkout -b fix/bug-critico
# ... arreglar bug ...
git commit -m "fix: bug crítico resuelto"
git push origin fix/bug-critico
# ... crear PR y mergear a main ...

# Tú sincronizas al padre
cd beautystyle
.\scripts\sync-from-subrepos.ps1 backend
git add backend
git commit -m "sync: actualización desde backend"
git push
```

### Caso 3: Trabajo Simultáneo

```bash
# Tú trabajas en el padre
cd beautystyle
# ... hacer cambios en backend ...

# Antes de commit, sincronizar cambios remotos
.\scripts\sync-from-subrepos.ps1 backend

# Ahora hacer tu commit
git add .
git commit -m "feat: nueva funcionalidad"

# Sincronizar tus cambios a los subrepos
.\scripts\sync-to-subrepos.ps1 backend
```

## ⚙️ Configuración Avanzada

### Ignorar Archivos en Sincronización

Si hay archivos que no quieres sincronizar, agrégalos al `.gitignore` de cada subrepo:

```bash
# En backend/.gitignore
node_modules/
dist/
.env
```

### Sincronización Selectiva

Puedes modificar los scripts para sincronizar solo ciertos archivos o carpetas específicas.

### GitHub Actions para Sincronización Automática

Puedes crear un workflow de GitHub Actions que sincronice automáticamente cuando se hace push al padre:

```yaml
# .github/workflows/sync-subrepos.yml
name: Sync to Subrepos
on:
  push:
    branches: [main, master]
jobs:
  sync:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Sync to subrepos
        run: |
          ./scripts/sync-to-subrepos.sh all
```

## 🔍 Verificar Estado de Sincronización

```bash
# Ver estado de cada subrepo
cd backend && git status && cd ..
cd backoffice && git status && cd ..
cd mobile && git status && cd ..

# Ver diferencias entre padre y subrepos
cd backend
git diff HEAD origin/main
cd ..
```

## ⚠️ Resolución de Conflictos

Si hay conflictos entre el padre y un subrepo:

```bash
# 1. Sincronizar cambios remotos primero
.\scripts\sync-from-subrepos.ps1 backend

# 2. Resolver conflictos manualmente si es necesario
cd backend
# ... resolver conflictos ...
git add .
git commit -m "fix: resolver conflictos"

# 3. Sincronizar de vuelta
cd ..
.\scripts\sync-to-subrepos.ps1 backend
```

## 📚 Mejores Prácticas

1. **Siempre sincronizar antes de trabajar**: `sync-from-subrepos` antes de hacer cambios
2. **Sincronizar después de commits**: `sync-to-subrepos` después de cada commit importante
3. **Comunicar cambios grandes**: Avisa a los colaboradores cuando hagas cambios grandes
4. **Revisar antes de sincronizar**: Verifica los cambios antes de sincronizar
5. **Usar branches**: Trabaja en branches para evitar conflictos

## 🎉 Ventajas de Este Flujo

- ✅ **Trabajas en un solo lugar** (repositorio padre)
- ✅ **Colaboradores trabajan independientemente** (subrepositorios)
- ✅ **Sincronización automática** con scripts
- ✅ **Historial completo** en cada repositorio
- ✅ **Flexibilidad** para trabajar de ambas formas
