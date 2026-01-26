# ✅ Cómo Verificar que los 3 Subrepositorios y el Padre Funcionan

Esta guía te muestra cómo verificar que todo está configurado correctamente.

## 🔍 Verificación Manual Rápida

### 1. Verificar Repositorio Padre

```powershell
# Desde la raíz del proyecto
cd C:\Proyectos\rosy

# Verificar remote
git remote -v
# Debe mostrar: https://github.com/Alexis910505/beautystyle.git

# Verificar rama
git branch
# Debe mostrar: * main

# Verificar estado
git status
# Debe estar limpio o mostrar cambios pendientes
```

### 2. Verificar Backend

```powershell
cd backend

# Verificar remote
git remote -v
# Debe mostrar: https://github.com/Alexis910505/beautystyle-backend.git

# Verificar rama
git branch
# Debe mostrar: * main

# Verificar si el repositorio remoto existe
git ls-remote --heads origin main
# Si funciona, el repositorio existe en GitHub

cd ..
```

### 3. Verificar Backoffice

```powershell
cd backoffice

# Verificar remote
git remote -v
# Debe mostrar: https://github.com/Alexis910505/beautystyle-backoffice.git

# Verificar rama
git branch
# Debe mostrar: * main

# Verificar si el repositorio remoto existe
git ls-remote --heads origin main

cd ..
```

### 4. Verificar Mobile

```powershell
cd mobile

# Verificar remote
git remote -v
# Debe mostrar: https://github.com/Alexis910505/beautystyle-mobile.git

# Verificar rama
git branch
# Debe mostrar: * main

# Verificar si el repositorio remoto existe
git ls-remote --heads origin main

cd ..
```

## 🧪 Prueba de Funcionamiento

### Prueba 1: Sincronizar del Padre a los Subrepos

```powershell
# 1. Hacer un cambio pequeño en el padre
cd C:\Proyectos\rosy
echo "# Test" >> test-sync.txt

# 2. Commit en el padre
git add test-sync.txt
git commit -m "test: prueba de sincronización"

# 3. Sincronizar a los subrepos
.\scripts\sync-to-subrepos.ps1 all

# 4. Verificar que el archivo apareció en cada subrepo
cd backend
git log --oneline -1
# Debe mostrar el commit de sincronización
cd ..

cd backoffice
git log --oneline -1
cd ..

cd mobile
git log --oneline -1
cd ..
```

### Prueba 2: Sincronizar de Subrepos al Padre

```powershell
# 1. Hacer un cambio en un subrepo
cd backend
echo "# Backend test" >> backend-test.txt
git add backend-test.txt
git commit -m "test: cambio desde backend"
git push origin main

# 2. Sincronizar al padre
cd ..
.\scripts\sync-from-subrepos.ps1 backend

# 3. Verificar que el cambio está en el padre
git log --oneline -1
# Debe mostrar el commit de sincronización
```

### Prueba 3: Verificar que los Repositorios Remotos Tienen Código

```powershell
# Verificar backend en GitHub
Start-Process "https://github.com/Alexis910505/beautystyle-backend"

# Verificar backoffice en GitHub
Start-Process "https://github.com/Alexis910505/beautystyle-backoffice"

# Verificar mobile en GitHub
Start-Process "https://github.com/Alexis910505/beautystyle-mobile"
```

## ✅ Checklist de Verificación

Marca cada item cuando esté correcto:

- [ ] Repositorio padre tiene remote correcto
- [ ] Repositorio padre está en rama `main`
- [ ] Backend tiene remote correcto
- [ ] Backend está en rama `main`
- [ ] Backend tiene repositorio en GitHub (verificable con `git ls-remote`)
- [ ] Backoffice tiene remote correcto
- [ ] Backoffice está en rama `main`
- [ ] Backoffice tiene repositorio en GitHub
- [ ] Mobile tiene remote correcto
- [ ] Mobile está en rama `main`
- [ ] Mobile tiene repositorio en GitHub
- [ ] Scripts de sincronización existen en `scripts/`
- [ ] Prueba de sincronización padre → subrepos funciona
- [ ] Prueba de sincronización subrepos → padre funciona

## 🐛 Solución de Problemas

### Error: "repository not found"

**Problema:** El repositorio no existe en GitHub.

**Solución:** Crea el repositorio en GitHub:
1. Ve a https://github.com/new
2. Crea el repositorio con el nombre correcto
3. No inicialices con README
4. Ejecuta: `git push -u origin main` desde la carpeta correspondiente

### Error: "remote origin already exists"

**Problema:** El remote ya existe pero apunta al lugar incorrecto.

**Solución:**
```powershell
cd backend  # o backoffice o mobile
git remote remove origin
git remote add origin https://github.com/Alexis910505/beautystyle-[nombre].git
```

### Error: "src refspec main does not match any"

**Problema:** No hay commits en la rama local.

**Solución:**
```powershell
git add .
git commit -m "Initial commit"
git push -u origin main
```

### Los Scripts No Funcionan

**Problema:** Los scripts de PowerShell tienen errores.

**Solución:** Usa los scripts de Bash o ejecuta los comandos manualmente siguiendo la documentación en `docs/FLUJO_TRABAJO_HIBRIDO.md`.

## 📊 Resumen de Comandos Útiles

```powershell
# Verificar configuración de todos los repos
cd C:\Proyectos\rosy
git remote -v
cd backend; git remote -v; cd ..
cd backoffice; git remote -v; cd ..
cd mobile; git remote -v; cd ..

# Verificar ramas
git branch
cd backend; git branch; cd ..
cd backoffice; git branch; cd ..
cd mobile; git branch; cd ..

# Verificar si los repos remotos existen
cd backend; git ls-remote --heads origin main; cd ..
cd backoffice; git ls-remote --heads origin main; cd ..
cd mobile; git ls-remote --heads origin main; cd ..
```

## 🎯 Estado Esperado

Cuando todo funciona correctamente:

1. **Repositorio Padre:**
   - Remote: `https://github.com/Alexis910505/beautystyle.git`
   - Rama: `main`
   - Contiene: backend/, backoffice/, mobile/, docs/, scripts/

2. **Backend:**
   - Remote: `https://github.com/Alexis910505/beautystyle-backend.git`
   - Rama: `main`
   - Contiene: Todo el código del backend

3. **Backoffice:**
   - Remote: `https://github.com/Alexis910505/beautystyle-backoffice.git`
   - Rama: `main`
   - Contiene: Todo el código del backoffice

4. **Mobile:**
   - Remote: `https://github.com/Alexis910505/beautystyle-mobile.git`
   - Rama: `main`
   - Contiene: Todo el código del mobile

5. **Sincronización:**
   - `sync-to-subrepos.ps1` funciona correctamente
   - `sync-from-subrepos.ps1` funciona correctamente

## 📚 Ver También

- [FLUJO_TRABAJO_HIBRIDO.md](./FLUJO_TRABAJO_HIBRIDO.md) - Cómo trabajar con el flujo híbrido
- [SETUP_SUBREPOS.md](./SETUP_SUBREPOS.md) - Configuración inicial
