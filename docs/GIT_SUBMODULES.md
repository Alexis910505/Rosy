# 🔗 Git Submodules - Múltiples Repositorios en Uno

Esta guía explica cómo convertir el proyecto en una estructura con **Git Submodules**, donde cada área (backend, backoffice, mobile) es un repositorio independiente dentro de un repositorio padre.

## 🎯 ¿Qué son los Submodules?

Los **Git Submodules** permiten tener repositorios anidados. Cada submodule es un repositorio Git independiente que se referencia desde el repositorio padre.

### Ventajas:
- ✅ Cada equipo trabaja en su propio repositorio
- ✅ Historial independiente por área
- ✅ Permisos y colaboradores específicos por repo
- ✅ Clonado independiente más simple
- ✅ Releases y versiones independientes

### Estructura Resultante:
```
beautystyle/              # Repositorio padre
├── .gitmodules          # Configuración de submodules
├── README.md
├── docs/                 # Documentación compartida
├── backend/              # Submodule → repositorio independiente
├── backoffice/           # Submodule → repositorio independiente
└── mobile/               # Submodule → repositorio independiente
```

## 📋 Pasos para Convertir a Submodules

### Paso 1: Crear Repositorios Separados en GitHub

Necesitas crear 3 repositorios nuevos en GitHub:

1. **beautystyle-backend** → `https://github.com/Alexis910505/beautystyle-backend.git`
2. **beautystyle-backoffice** → `https://github.com/Alexis910505/beautystyle-backoffice.git`
3. **beautystyle-mobile** → `https://github.com/Alexis910505/beautystyle-mobile.git`

### Paso 2: Preparar las Carpetas como Repositorios Independientes

```bash
# Para Backend
cd backend
git init
git add .
git commit -m "Initial commit: Backend NestJS"
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-backend.git
git push -u origin main

# Para Backoffice
cd ../backoffice
git init
git add .
git commit -m "Initial commit: Backoffice Next.js"
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-backoffice.git
git push -u origin main

# Para Mobile
cd ../mobile
git init
git add .
git commit -m "Initial commit: Mobile Flutter"
git branch -M main
git remote add origin https://github.com/Alexis910505/beautystyle-mobile.git
git push -u origin main
```

### Paso 3: Convertir a Submodules en el Repositorio Padre

```bash
# Volver a la raíz
cd ..

# Eliminar las carpetas del índice (pero mantener los archivos)
git rm -r --cached backend backoffice mobile

# Agregar como submodules
git submodule add https://github.com/Alexis910505/beautystyle-backend.git backend
git submodule add https://github.com/Alexis910505/beautystyle-backoffice.git backoffice
git submodule add https://github.com/Alexis910505/beautystyle-mobile.git mobile

# Commit de los cambios
git add .gitmodules
git commit -m "refactor: convertir a estructura de submodules"
git push origin master
```

## 🚀 Trabajar con Submodules

### Clonar el Repositorio Completo

```bash
# Clonar con submodules
git clone --recurse-submodules https://github.com/Alexis910505/beautystyle.git

# O si ya clonaste sin submodules
git clone https://github.com/Alexis910505/beautystyle.git
cd beautystyle
git submodule update --init --recursive
```

### Clonar Solo un Submodule (Trabajo Independiente)

```bash
# Clonar solo el backend
git clone https://github.com/Alexis910505/beautystyle-backend.git
cd beautystyle-backend
npm install
npm run start:dev

# Clonar solo el backoffice
git clone https://github.com/Alexis910505/beautystyle-backoffice.git
cd beautystyle-backoffice
npm install
npm run dev

# Clonar solo el mobile
git clone https://github.com/Alexis910505/beautystyle-mobile.git
cd beautystyle-mobile
flutter pub get
flutter run
```

### Trabajar en un Submodule

```bash
# Entrar al submodule
cd backend

# Trabajar normalmente
git checkout -b feature/nueva-funcionalidad
# ... hacer cambios ...
git add .
git commit -m "feat: nueva funcionalidad"
git push origin feature/nueva-funcionalidad

# Actualizar el repositorio padre con la nueva versión
cd ..
git add backend
git commit -m "chore: actualizar submodule backend"
git push
```

### Actualizar Submodules

```bash
# Actualizar todos los submodules a la última versión
git submodule update --remote

# Actualizar un submodule específico
git submodule update --remote backend
```

## 📝 Archivo .gitmodules

Después de agregar los submodules, se crea automáticamente `.gitmodules`:

```ini
[submodule "backend"]
    path = backend
    url = https://github.com/Alexis910505/beautystyle-backend.git

[submodule "backoffice"]
    path = backoffice
    url = https://github.com/Alexis910505/beautystyle-backoffice.git

[submodule "mobile"]
    path = mobile
    url = https://github.com/Alexis910505/beautystyle-mobile.git
```

## ⚠️ Consideraciones Importantes

### 1. El Repositorio Padre Solo Referencia Commits

El repositorio padre guarda una referencia al commit específico de cada submodule, no el código completo. Esto significa:
- Cada submodule tiene su propio historial
- El repositorio padre es ligero
- Necesitas actualizar el padre cuando cambias un submodule

### 2. Colaboradores Nuevos

Cuando alguien clona el repositorio padre, debe inicializar los submodules:

```bash
git clone --recurse-submodules https://github.com/Alexis910505/beautystyle.git
```

O después de clonar:

```bash
git submodule update --init --recursive
```

### 3. Trabajo en Equipo

- **Backend Team**: Trabaja directamente en `beautystyle-backend`
- **Frontend Team**: Trabaja directamente en `beautystyle-backoffice`
- **Mobile Team**: Trabaja directamente en `beautystyle-mobile`
- **DevOps/Lead**: Mantiene el repositorio padre y actualiza referencias

## 🔄 Migración desde Estructura Actual

Si ya tienes el proyecto en un solo repositorio, aquí está el proceso completo:

### Opción A: Migración Manual (Recomendada)

1. Crear los 3 repositorios nuevos en GitHub
2. Hacer push de cada carpeta a su repositorio
3. Convertir a submodules en el repositorio padre
4. Actualizar documentación

### Opción B: Script de Migración

Puedo crear un script que automatice todo el proceso.

## 🔄 Flujo de Trabajo Híbrido (Recomendado)

Si quieres trabajar en el **repositorio padre** con todo el código, pero mantener los **subrepositorios sincronizados**, usa el **Flujo de Trabajo Híbrido**.

Ver la guía completa en [FLUJO_TRABAJO_HIBRIDO.md](./FLUJO_TRABAJO_HIBRIDO.md)

Este flujo te permite:
- ✅ Trabajar en el repositorio padre (todo el código en un lugar)
- ✅ Mantener subrepositorios sincronizados automáticamente
- ✅ Colaboradores trabajan en subrepositorios independientes
- ✅ Sincronización bidireccional con scripts

## 📚 Referencias

- [Git Submodules Documentation](https://git-scm.com/book/en/v2/Git-Tools-Submodules)
- [GitHub Submodules Guide](https://github.blog/2016-02-01-working-with-submodules/)
- [Flujo de Trabajo Híbrido](./FLUJO_TRABAJO_HIBRIDO.md) - Trabajar en el padre con sincronización automática

## ❓ ¿Cuándo Usar Submodules?

**Usa Submodules si:**
- ✅ Tienes equipos separados por área
- ✅ Quieres historiales independientes
- ✅ Necesitas permisos diferentes por repo
- ✅ Quieres releases independientes

**Usa Flujo Híbrido si:**
- ✅ Trabajas en los 3 proyectos simultáneamente
- ✅ Quieres ver todo el código en un solo lugar
- ✅ Necesitas sincronización bidireccional automática

**No uses Submodules si:**
- ❌ El proyecto es pequeño y un solo equipo
- ❌ Necesitas cambios frecuentes entre áreas
- ❌ Prefieres simplicidad sobre separación
