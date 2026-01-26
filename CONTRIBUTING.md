# Guía de Contribución

Gracias por tu interés en contribuir al proyecto BeautyStyle. Esta guía te ayudará a mantener un formato profesional en tus commits y contribuciones.

## 📋 Convenciones de Commits

Seguimos el estándar **Conventional Commits** para mantener un historial limpio y profesional.

### Formato

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Tipos de Commit (Type)

- **feat**: Nueva funcionalidad
- **fix**: Corrección de bug
- **docs**: Cambios en documentación
- **style**: Cambios de formato (espacios, comas, etc.)
- **refactor**: Refactorización de código sin cambios funcionales
- **test**: Agregar o modificar tests
- **chore**: Tareas de mantenimiento (dependencias, config, etc.)
- **perf**: Mejoras de rendimiento
- **ci**: Cambios en CI/CD
- **build**: Cambios en sistema de build
- **revert**: Revertir un commit anterior

### Scope (Opcional)

Indica el área del proyecto afectada:
- `backend`: Cambios en el backend NestJS
- `backoffice`: Cambios en el panel web Next.js
- `mobile`: Cambios en la app Flutter
- `docs`: Cambios en documentación
- `scripts`: Cambios en scripts de automatización
- `config`: Cambios en configuración

### Subject

- Usar **imperativo, presente**: "agrega" no "agregué" ni "agregando"
- Primera letra en **minúscula**
- **Sin punto** al final
- **Máximo 50 caracteres**
- Ser específico y claro

### Body (Opcional)

- Explicar el **"qué"** y **"por qué"**, no el "cómo"
- Separar del subject con **línea en blanco**
- Usar **imperativo, presente**
- Máximo 72 caracteres por línea

### Footer (Opcional)

- Referencias a issues: `Closes #123`, `Fixes #456`
- Breaking changes: `BREAKING CHANGE: descripción del cambio`

## ✅ Ejemplos de Commits Correctos

```bash
feat(backend): agregar endpoint de autenticación JWT

Implementa autenticación basada en JWT para usuarios y staff.
Incluye guards y estrategias de validación.

Closes #45

fix(mobile): corregir validación de formulario de registro

El formulario no validaba correctamente números de teléfono
con formato internacional.

docs: actualizar guía de instalación

Agrega instrucciones para Windows y Linux.

refactor(backoffice): simplificar lógica de gestión de estado

Extrae lógica compleja a hooks personalizados para mejorar
mantenibilidad.

chore: actualizar dependencias a versiones seguras

Actualiza NestJS a 11.0.0 y Next.js a 14.0.4 para corregir
vulnerabilidades de seguridad.
```

## ❌ Ejemplos de Commits Incorrectos

```bash
# Mal: muy vago
fix: arreglo

# Mal: usa pasado
feat: agregué nueva funcionalidad

# Mal: muy largo
feat(backend): agregar sistema completo de autenticación con JWT, refresh tokens, y validación de roles

# Mal: sin tipo
agregar endpoint de usuarios

# Mal: con punto al final
feat(mobile): agregar pantalla de perfil.
```

## 🔧 Configuración de Git

El proyecto incluye un template de commit message. Para usarlo:

```bash
# Ya está configurado en el repositorio
git commit
# Se abrirá el editor con el template
```

## 📝 Flujo de Trabajo

### Para el Repositorio Padre

1. **Crear branch descriptivo:**
   ```bash
   git checkout -b feat/nueva-funcionalidad
   # o
   git checkout -b fix/correccion-bug
   ```

2. **Hacer cambios y commits:**
   ```bash
   git add .
   git commit -m "feat(backend): agregar nueva funcionalidad"
   ```

3. **Sincronizar con subrepositorios:**
   ```bash
   .\scripts\sync-to-subrepos.ps1 all
   ```

4. **Push:**
   ```bash
   git push origin feat/nueva-funcionalidad
   ```

### Para Subrepositorios

1. **Crear branch:**
   ```bash
   cd backend
   git checkout -b feat/nueva-funcionalidad
   ```

2. **Hacer cambios y commits:**
   ```bash
   git add .
   git commit -m "feat: agregar nueva funcionalidad"
   ```

3. **Push:**
   ```bash
   git push origin feat/nueva-funcionalidad
   ```

## 🎯 Mejores Prácticas

1. **Commits atómicos**: Un commit = un cambio lógico
2. **Mensajes claros**: Que expliquen el "qué" y "por qué"
3. **Frecuencia**: Hacer commits frecuentes, no acumular cambios
4. **Revisar antes de commitear**: `git diff` y `git status`
5. **No commitear archivos temporales**: Verificar `.gitignore`

## 📚 Recursos

- [Conventional Commits](https://www.conventionalcommits.org/)
- [Git Best Practices](https://git-scm.com/book)
- [FLUJO_TRABAJO_HIBRIDO.md](./docs/FLUJO_TRABAJO_HIBRIDO.md)

## ❓ Preguntas

Si tienes dudas sobre cómo hacer un commit, consulta:
- Este documento
- Los commits anteriores en el historial
- El template en `.gitmessage`
