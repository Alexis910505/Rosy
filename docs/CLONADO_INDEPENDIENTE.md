# 📥 Guía de Clonado Independiente

Este documento explica cómo clonar y trabajar solo con una parte específica del proyecto (backend, backoffice o mobile) sin necesidad de descargar todo el repositorio.

## 🎯 ¿Por qué clonar solo una carpeta?

- **Menor tamaño**: Solo descargas lo que necesitas
- **Más rápido**: Clonado e instalación más rápidos
- **Enfoque**: Solo ves el código relevante para tu trabajo
- **Independencia**: Cada equipo puede trabajar sin interferencias

## 🚀 Métodos de Clonado

### Método 1: Git Sparse Checkout (Recomendado)

Este método te permite clonar solo carpetas específicas del repositorio.

#### Para Backend

```bash
# 1. Crear directorio
mkdir rosy-backend
cd rosy-backend

# 2. Inicializar git
git init

# 3. Agregar remote
git remote add origin https://github.com/Alexis910505/beautystyle.git

# 4. Habilitar sparse checkout
git config core.sparseCheckout true

# 5. Especificar carpetas a incluir
echo "backend/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
echo "docker-compose.yml" >> .git/info/sparse-checkout
echo ".gitignore" >> .git/info/sparse-checkout
echo "README.md" >> .git/info/sparse-checkout

# 6. Clonar
git pull origin master

# 7. Instalar dependencias
cd backend
npm install
```

#### Para Backoffice

```bash
mkdir rosy-backoffice
cd rosy-backoffice
git init
git remote add origin https://github.com/Alexis910505/beautystyle.git
git config core.sparseCheckout true
echo "backoffice/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
echo ".gitignore" >> .git/info/sparse-checkout
echo "README.md" >> .git/info/sparse-checkout
git pull origin master
cd backoffice
npm install
```

#### Para Mobile

```bash
mkdir rosy-mobile
cd rosy-mobile
git init
git remote add origin https://github.com/Alexis910505/beautystyle.git
git config core.sparseCheckout true
echo "mobile/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
echo ".gitignore" >> .git/info/sparse-checkout
echo "README.md" >> .git/info/sparse-checkout
git pull origin master
cd mobile
flutter pub get
```

### Método 2: Clonar Todo (Más Simple)

Si prefieres simplicidad, simplemente clona todo y trabaja solo en tu carpeta:

```bash
git clone https://github.com/Alexis910505/beautystyle.git
cd beautystyle

# Trabaja solo en tu área
cd backend    # o backoffice o mobile
```

## 🔄 Trabajar con Cambios

### Si usaste Sparse Checkout

Puedes trabajar normalmente con git:

```bash
# Ver cambios
git status

# Agregar cambios
git add backend/src/...

# Commit
git commit -m "feat: nueva funcionalidad"

# Push
git push origin master
```

### Actualizar desde el repositorio

```bash
git pull origin master
```

## 📝 Notas Importantes

1. **Cada carpeta es independiente**: Tienen sus propias dependencias y configuraciones
2. **Documentación compartida**: La carpeta `docs/` es útil para todos
3. **docker-compose.yml**: Útil si trabajas en backend
4. **README.md principal**: Contiene información general del proyecto

## 🛠️ Estructura de Carpetas Incluidas

### Backend incluye:
- `backend/` - Todo el código del backend
- `docs/` - Documentación compartida
- `docker-compose.yml` - Para levantar la base de datos
- `.gitignore` y `README.md` - Archivos raíz

### Backoffice incluye:
- `backoffice/` - Todo el código del frontend web
- `docs/` - Documentación compartida
- `.gitignore` y `README.md` - Archivos raíz

### Mobile incluye:
- `mobile/` - Todo el código de la app Flutter
- `docs/` - Documentación compartida
- `.gitignore` y `README.md` - Archivos raíz

## ❓ Preguntas Frecuentes

**P: ¿Puedo cambiar de carpeta después?**
R: Sí, puedes agregar más carpetas al sparse-checkout editando `.git/info/sparse-checkout`

**P: ¿Los commits afectan a otros?**
R: No, cada carpeta es independiente. Solo afectas tu área de trabajo.

**P: ¿Necesito clonar todo para hacer un PR?**
R: No, puedes hacer PRs trabajando solo en tu carpeta.

**P: ¿Qué pasa si necesito ver código de otra carpeta?**
R: Puedes agregarla temporalmente al sparse-checkout o clonar todo el repo.
