# 🚀 Configuración de Subrepositorios

Guía paso a paso para configurar los subrepositorios independientes.

## 📋 Pasos Rápidos

### Paso 1: Crear Repositorios en GitHub

Crea los siguientes 3 repositorios en GitHub (pueden estar vacíos):

1. **beautystyle-backend** → `https://github.com/Alexis910505/beautystyle-backend.git`
2. **beautystyle-backoffice** → `https://github.com/Alexis910505/beautystyle-backoffice.git`
3. **beautystyle-mobile** → `https://github.com/Alexis910505/beautystyle-mobile.git`

**Cómo crear:**
- Ve a https://github.com/new
- Nombre: `beautystyle-backend` (sin inicializar con README)
- Repite para los otros dos

### Paso 2: Ejecutar Script de Configuración

```bash
# En Windows (PowerShell):
.\scripts\setup-subrepos.ps1

# En Linux/Mac:
./scripts/setup-subrepos.sh
```

**¿Qué hace el script?**
- ✅ Inicializa git en cada carpeta (si no está inicializado)
- ✅ Configura el remote origin apuntando a GitHub
- ✅ Hace commit inicial de todos los archivos
- ✅ Intenta hacer push a GitHub
- ✅ Te indica si falta crear algún repositorio

### Paso 3: Verificar

Después de ejecutar el script, verifica que todo esté correcto:

```bash
# Verificar backend
cd backend
git remote -v
git status
cd ..

# Verificar backoffice
cd backoffice
git remote -v
git status
cd ..

# Verificar mobile
cd mobile
git remote -v
git status
cd ..
```

## 🔧 Configuración Manual (Si el Script Falla)

Si prefieres hacerlo manualmente o el script tiene problemas:

### Backend

```bash
cd backend
git init
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-backend.git
git add .
git commit -m "Initial commit: Backend NestJS"
git push -u origin main
cd ..
```

### Backoffice

```bash
cd backoffice
git init
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-backoffice.git
git add .
git commit -m "Initial commit: Backoffice Next.js"
git push -u origin main
cd ..
```

### Mobile

```bash
cd mobile
git init
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-mobile.git
git add .
git commit -m "Initial commit: Mobile Flutter"
git push -u origin main
cd ..
```

## ✅ Verificación Final

Después de configurar todo, verifica que puedas:

1. **Ver los repositorios en GitHub** con todo el código
2. **Clonar un subrepositorio independientemente**:
   ```bash
   git clone https://github.com/Alexis910505/beautystyle-backend.git
   ```
3. **Usar los scripts de sincronización**:
   ```bash
   .\scripts\sync-to-subrepos.ps1 all
   ```

## 🎯 Próximos Pasos

Una vez configurados los subrepositorios:

1. **Instalar git hooks** (opcional, para sincronización automática):
   ```bash
   .\scripts\install-git-hooks.ps1
   ```

2. **Probar sincronización**:
   ```bash
   # Hacer un cambio en el padre
   # ... editar archivo ...
   git add .
   git commit -m "test: prueba de sincronización"
   
   # Sincronizar a subrepos
   .\scripts\sync-to-subrepos.ps1 all
   ```

3. **Compartir con colaboradores**:
   - Cada colaborador puede clonar su subrepositorio
   - Tú trabajas en el repositorio padre
   - Usas los scripts para sincronizar

## ❓ Problemas Comunes

### Error: "remote origin already exists"

Si el remote ya existe pero apunta al repositorio padre:

```bash
cd backend
git remote remove origin
git remote add origin https://github.com/Alexis910505/beautystyle-backend.git
```

### Error: "repository not found"

Asegúrate de haber creado el repositorio en GitHub primero.

### Error: "authentication failed"

Verifica que tengas permisos para hacer push a los repositorios.

## 📚 Ver También

- [FLUJO_TRABAJO_HIBRIDO.md](./FLUJO_TRABAJO_HIBRIDO.md) - Cómo trabajar con el flujo híbrido
- [GIT_SUBMODULES.md](./GIT_SUBMODULES.md) - Información sobre Git Submodules
