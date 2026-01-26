# 📁 Estructura del Proyecto

Este documento describe la organización del proyecto Rosy.

## Estructura General

```
rosy/
├── backend/          # API REST (NestJS)
├── backoffice/      # Panel de administración (Next.js)
├── mobile/          # Aplicación móvil (Flutter)
├── docs/            # Documentación general del proyecto
├── scripts/         # Scripts de utilidad (Git, subrepos, etc.)
└── .github/         # Configuración de GitHub Actions
```

## Backend (`backend/`)

```
backend/
├── src/              # Código fuente
│   ├── main.ts      # Punto de entrada
│   ├── app.module.ts # Módulo principal
│   ├── auth/        # Autenticación
│   ├── users/       # Usuarios
│   ├── businesses/  # Negocios
│   ├── services/    # Servicios
│   ├── appointments/# Citas
│   └── ...
├── migrations/      # Migraciones de base de datos
├── scripts/         # Scripts de utilidad
├── uploads/         # Archivos subidos (logos, etc.)
├── dist/            # Código compilado (ignorado)
├── package.json
├── docker-compose.yml
└── ENV_SETUP.md     # Guía de configuración de variables de entorno
```

## Backoffice (`backoffice/`)

```
backoffice/
├── src/
│   ├── app/         # Rutas de Next.js
│   ├── components/  # Componentes React
│   └── lib/         # Utilidades
├── public/          # Archivos estáticos
├── package.json
└── ENV_SETUP.md     # Guía de configuración de variables de entorno
```

## Mobile (`mobile/`)

```
mobile/
├── lib/
│   ├── app/         # Configuración de la app
│   ├── core/        # Lógica core
│   ├── data/        # Repositorios y modelos
│   └── presentation/# UI y controladores
├── android/         # Configuración Android
├── ios/             # Configuración iOS
└── pubspec.yaml
```

## Documentación (`docs/`)

La documentación está organizada por temas:

- **Configuración**: `CONFIGURACION_*.md`
- **Deployment**: `DEPLOY_*.md`
- **Troubleshooting**: `SOLUCION_*.md`, `VERIFICAR_*.md`
- **Guías**: `QUICK_START.md`, `API_ENDPOINTS.md`, etc.

## Scripts (`scripts/`)

Scripts de utilidad para:
- Configuración de Git hooks
- Sincronización de subrepositorios
- Verificación de setup

## Archivos de Configuración

### Raíz del proyecto
- `.gitignore` - Archivos ignorados por Git
- `README.md` - Documentación principal
- `CONTRIBUTING.md` - Guía de contribución

### GitHub Actions (`.github/workflows/`)
- `deploy-backoffice.yml` - Deploy automático a Vercel
- `deploy-backend.yml` - Deploy automático a Railway/Render

## Archivos Sensibles (NO subir al repo)

- `backend/.env` - Variables de entorno del backend
- `backoffice/.env.local` - Variables de entorno del backoffice
- `*.key`, `*.pem` - Claves privadas
- `secrets.json` - Archivos de secrets

Ver `docs/SECURITY.md` para más información sobre seguridad.

## Organización de Documentación

### Backend
- `backend/README.md` - Documentación del backend
- `backend/DATABASE_SETUP.md` - Configuración de base de datos
- `backend/ENV_SETUP.md` - Variables de entorno

### Backoffice
- `backoffice/README.md` - Documentación del backoffice
- `backoffice/ENV_SETUP.md` - Variables de entorno

### Mobile
- `mobile/README.md` - Documentación de la app móvil

## Notas

- Los archivos `dist/`, `build/`, `node_modules/` están en `.gitignore`
- Los archivos `.env` nunca se suben al repositorio
- La documentación de deployment está en `docs/` y en las carpetas individuales
