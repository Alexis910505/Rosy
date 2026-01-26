# ⚙️ Configuración Profesional de Git

Este documento describe la configuración profesional de Git para el proyecto BeautyStyle.

## 📋 Archivos de Configuración

### `.gitattributes`
Normaliza los line endings automáticamente:
- Archivos de código fuente: LF (Linux/Mac)
- Scripts PowerShell: CRLF (Windows)
- Archivos binarios: sin modificación
- Documentación: LF

### `.gitmessage`
Template de commit message que se abre automáticamente al hacer `git commit`. Incluye:
- Tipos de commit estándar
- Formato Conventional Commits
- Ejemplos de uso

### `.gitignore`
Excluye archivos innecesarios:
- Dependencias (node_modules, .dart_tool)
- Build outputs (dist, build)
- Archivos temporales
- Configuraciones de IDE
- Archivos del sistema operativo
- Logs y caches

### `CONTRIBUTING.md`
Guía completa de contribución con:
- Convenciones de commits
- Ejemplos correctos e incorrectos
- Flujo de trabajo
- Mejores prácticas

## 🔧 Configuración Local de Git

El repositorio está configurado con:

```bash
# Template de commit message
commit.template = .gitmessage

# Normalización de line endings
core.autocrlf = true

# Ignorar cambios de permisos (Windows)
core.filemode = false
```

## 📝 Convenciones de Commits

Seguimos el estándar **Conventional Commits**:

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Tipos Principales:
- `feat`: Nueva funcionalidad
- `fix`: Corrección de bug
- `docs`: Documentación
- `refactor`: Refactorización
- `chore`: Mantenimiento
- `test`: Tests
- `perf`: Rendimiento
- `ci`: CI/CD

### Ejemplo:
```bash
feat(backend): agregar endpoint de autenticación JWT

Implementa autenticación basada en JWT para usuarios y staff.
Incluye guards y estrategias de validación.

Closes #45
```

## ✅ Verificar Configuración

```bash
# Ver configuración local
git config --local --list

# Ver template de commit
cat .gitmessage

# Ver .gitattributes
cat .gitattributes

# Probar commit (se abrirá el template)
git commit
```

## 🎯 Beneficios

1. **Historial Limpio**: Commits consistentes y profesionales
2. **Normalización**: Line endings correctos en todos los sistemas
3. **Colaboración**: Fácil de entender para nuevos colaboradores
4. **Automatización**: Template ayuda a mantener formato
5. **Trazabilidad**: Fácil identificar tipos de cambios

## 📚 Recursos

- [Conventional Commits](https://www.conventionalcommits.org/)
- [CONTRIBUTING.md](../CONTRIBUTING.md) - Guía completa
- [Git Attributes](https://git-scm.com/docs/gitattributes)
