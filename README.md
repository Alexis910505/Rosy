# BeautyStyle - Sistema de Reservas para Agencias de Belleza

Sistema completo de gestión de citas para agencias de belleza (uñas, pelo, etc.) con aplicación móvil Flutter, API REST y panel de administración.

## 🎯 Arquitectura

- **Frontend Cliente**: Flutter (iOS/Android)
- **Backend**: NestJS + PostgreSQL
- **Backoffice**: Next.js 14 + React + TypeScript
- **Tipo**: SaaS Multi-tenant (múltiples agencias)

## 📋 MVP - Funcionalidades Mínimas

### Cliente (App Flutter)
- ✅ Registro / Login (teléfono o email)
- ✅ Ver servicios (uñas, pelo, etc.) con precio y duración
- ✅ Ver calendario con horarios disponibles
- ✅ Reservar cita
- ✅ Ver / Cancelar cita
- ✅ Notificaciones (confirmación y recordatorio)

### Backoffice (Web)
- ✅ CRUD de servicios (crear/editar servicios, precio, duración)
- ✅ Gestión de empleados (quién atiende qué servicio)
- ✅ Horarios de trabajo (disponibilidad por empleado)
- ✅ Ver agenda del día/semana
- ✅ Cambiar estado de cita: pendiente / confirmada / completada / cancelada
- ✅ Bloquear horarios (vacaciones, break, no disponible)

## 🗄️ Modelo de Datos

Ver [ERD.md](./docs/ERD.md) para el diagrama completo de base de datos.

### Entidades Principales
- **User** (cliente)
- **Staff** (empleado)
- **Service** (servicio: uñas, pelo, etc.)
- **Appointment** (cita: fecha/hora, cliente, empleado, servicios, estado, total)
- **WorkingHours** (horarios por empleado)
- **TimeOff** (bloqueos: vacaciones, descansos)
- **Location** (sucursales, opcional)
- **Business** (agencia - multi-tenant)

## 🔌 API REST

Ver [API_ENDPOINTS.md](./docs/API_ENDPOINTS.md) para el listado completo de endpoints.

## 📱 Estructura Flutter

Ver [FLUTTER_STRUCTURE.md](./docs/FLUTTER_STRUCTURE.md) para la estructura de carpetas.

**Stack Flutter:**
- GetX (gestión de estado, routing, dependencias)
- Dio (HTTP client + interceptores para token)
- Freezed + JsonSerializable (modelos inmutables)
- SharedPreferences (almacenamiento local)

## 🚀 Roadmap

### Fase 1 - MVP
1. ✅ Pantallas básicas (servicios, calendario, reservar)
2. ✅ Backend con auth + servicios + citas
3. ✅ Motor de disponibilidad
4. ✅ Backoffice: agenda + CRUD servicios/empleados
5. ✅ Notificaciones y recordatorios

### Fase 2 - Mejoras
- Pagos (depósito o pago completo)
- Cupones / promociones
- Confirmación automática por WhatsApp/SMS
- Políticas: cancelación con tiempo mínimo, no-show

### Fase 3 - Diferenciadores
- Elegir "empleado preferido"
- "Repetir cita" en 2 taps
- "Paquetes" (uñas + cejas con descuento)
- "Lista de espera" (si se libera un slot, avisar)
- Analytics para el dueño: ingresos por servicio/empleado

## 🔑 Características Clave

### Motor de Disponibilidad
- Horario del empleado (ej: Lun-Vie 9-6)
- Bloqueos (break, vacaciones)
- Citas ya reservadas
- Duración del servicio (30, 60, 90 min)
- Slots cada 15 min (configurable)

### Multi-tenant
Cada agencia tiene su propia cuenta con:
- Sus empleados
- Sus servicios
- Sus horarios
- Sus clientes

Ver [MULTI_TENANT.md](./docs/MULTI_TENANT.md) para detalles de implementación multi-tenant.

## 📂 Estructura del Proyecto

```
beautystyle/
├── backend/          # NestJS API
├── mobile/           # Flutter App Cliente
├── backoffice/       # Next.js Panel de Administración
└── docs/             # Documentación
```

## 👥 Trabajo Colaborativo Independiente

Este es un **monorepo** con 3 proyectos independientes. Cada colaborador puede trabajar solo en su área sin necesidad de clonar todo el proyecto.

### Opción 1: Clonar Todo el Repositorio (Recomendado)

```bash
git clone https://github.com/Alexis910505/beautystyle.git
cd beautystyle
```

Luego trabaja solo en la carpeta que te corresponda:
- **Backend**: `cd backend && npm install && npm run start:dev`
- **Backoffice**: `cd backoffice && npm install && npm run dev`
- **Mobile**: `cd mobile && flutter pub get && flutter run`

### Opción 2: Clonar Solo una Carpeta (Sparse Checkout)

Si solo necesitas trabajar en una parte específica, puedes usar **Git Sparse Checkout**:

#### Solo Backend
```bash
mkdir rosy-backend && cd rosy-backend
git init
git remote add origin https://github.com/Alexis910505/beautystyle.git
git config core.sparseCheckout true
echo "backend/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
git pull origin main
```

#### Solo Backoffice
```bash
mkdir rosy-backoffice && cd rosy-backoffice
git init
git remote add origin https://github.com/Alexis910505/beautystyle.git
git config core.sparseCheckout true
echo "backoffice/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
git pull origin main
```

#### Solo Mobile
```bash
mkdir rosy-mobile && cd rosy-mobile
git init
git remote add origin https://github.com/Alexis910505/beautystyle.git
git config core.sparseCheckout true
echo "mobile/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
git pull origin main
```

> **Nota**: Cada carpeta tiene su propio README con instrucciones específicas de instalación y configuración.

### Opción 3: Flujo Híbrido (Recomendado para Trabajo en Múltiples Áreas)

Si trabajas en **los 3 proyectos simultáneamente** pero quieres que **colaboradores trabajen independientemente**, usa el **Flujo de Trabajo Híbrido**:

- ✅ **Tú trabajas en el repositorio padre** (todo el código en un lugar)
- ✅ **Colaboradores trabajan en subrepositorios** independientes
- ✅ **Sincronización bidireccional automática** con scripts
- ✅ **Historial independiente** en cada subrepo

**Características:**
- Scripts para sincronizar cambios del padre → subrepos
- Scripts para sincronizar cambios de subrepos → padre
- Git hooks opcionales para sincronización automática
- Cada área puede tener su propio repositorio en GitHub

Ver la guía completa en [FLUJO_TRABAJO_HIBRIDO.md](./docs/FLUJO_TRABAJO_HIBRIDO.md)

### Opción 4: Git Submodules (Repositorios Completamente Independientes)

Si prefieres que cada área sea un **repositorio completamente independiente** sin sincronización automática:

- ✅ Repositorios separados en GitHub (beautystyle-backend, beautystyle-backoffice, beautystyle-mobile)
- ✅ Historial y versiones independientes
- ✅ Permisos y colaboradores específicos por repo
- ✅ Clonado más simple: `git clone https://github.com/Alexis910505/beautystyle-backend.git`

Ver la guía completa en [GIT_SUBMODULES.md](./docs/GIT_SUBMODULES.md)

## 🛠️ Tecnologías

- **Backend**: NestJS 11, PostgreSQL, TypeORM
- **Mobile**: Flutter, GetX, Dio, Freezed
- **Backoffice**: Next.js 14, React, TypeScript, Tailwind CSS
- **Notificaciones**: Firebase Cloud Messaging / Twilio (futuro)

## 📝 Próximos Pasos

1. **Configurar Base de Datos**: Ver `backend/DATABASE_SETUP.md`
2. Revisar el ERD en `docs/ERD.md`
3. Revisar los endpoints en `docs/API_ENDPOINTS.md`
4. Revisar la estructura Flutter en `docs/FLUTTER_STRUCTURE.md`
5. Revisar arquitectura multi-tenant en `docs/MULTI_TENANT.md`
6. Configurar el backend con NestJS
7. Crear la estructura base de Flutter
8. Implementar el motor de disponibilidad

## 🗄️ Configuración Rápida de Base de Datos

### Opción 1: Docker (Recomendado)
```bash
cd backend
docker-compose up -d
```

### Opción 2: PostgreSQL Local
Ver guía completa en `backend/DATABASE_SETUP.md`

## 🌐 Desplegar en Internet

### Backend (API)

El backend puede desplegarse en:
- **Railway (Recomendado):** PostgreSQL incluido, deploy automático, SSL gratuito
- **Render:** Similar a Railway, también muy fácil
- **Docker + VPS:** Para más control

Ver la guía completa en [DEPLOY_BACKEND.md](./docs/DEPLOY_BACKEND.md)

### Backoffice (Web)

El backoffice puede desplegarse en:
- **Vercel (Recomendado):** Deploy automático desde GitHub, SSL gratuito, CDN global
- **GitHub Pages:** Gratis, pero requiere export estático
- **Netlify:** Alternativa similar a Vercel

Ver la guía completa en [DEPLOY_BACKOFFICE.md](./docs/DEPLOY_BACKOFFICE.md)

### Deploy Rápido:

**Backend:**
- **Opción 1 (Temporal - Ngrok):** Ya configurado en `https://bilateral-nosebanded-erma.ngrok-free.dev/v1`
- **Opción 2 (Permanente - Railway):** Ve a https://railway.app, crea proyecto, agrega PostgreSQL, configura variables
- Ver [CONFIGURACION_NGROK.md](./docs/CONFIGURACION_NGROK.md) para ngrok
- Ver [DEPLOY_BACKEND.md](./docs/DEPLOY_BACKEND.md) para deploy permanente

**Backoffice con Vercel:**
1. Ve a https://vercel.com
2. Importa el repositorio
3. Configura `Root Directory: backoffice`
4. Agrega `NEXT_PUBLIC_API_URL` = `https://bilateral-nosebanded-erma.ngrok-free.dev/v1` (o URL permanente)
5. ¡Deploy automático!

## 📚 Documentación Completa

### 🚀 Inicio Rápido
- [QUICK_START.md](./docs/QUICK_START.md) - Guía de inicio rápido
- [SETUP_SUBREPOS.md](./docs/SETUP_SUBREPOS.md) - Configuración inicial de subrepositorios
- [VERIFICAR_FUNCIONAMIENTO.md](./docs/VERIFICAR_FUNCIONAMIENTO.md) - Cómo verificar que todo funciona
- [DEPLOY_BACKEND.md](./docs/DEPLOY_BACKEND.md) - **Desplegar backend en internet** 🚀
- [DEPLOY_BACKOFFICE.md](./docs/DEPLOY_BACKOFFICE.md) - **Desplegar backoffice en internet** 🌐

### 🔄 Flujo de Trabajo
- [FLUJO_TRABAJO_HIBRIDO.md](./docs/FLUJO_TRABAJO_HIBRIDO.md) - **Flujo híbrido: trabajar en el padre con sincronización automática** ⭐
- [CLONADO_INDEPENDIENTE.md](./docs/CLONADO_INDEPENDIENTE.md) - Cómo clonar solo una parte del proyecto
- [GIT_SUBMODULES.md](./docs/GIT_SUBMODULES.md) - Guía para usar Git Submodules

### 📖 Documentación Técnica
- [ERD.md](./docs/ERD.md) - Diagrama de base de datos
- [API_ENDPOINTS.md](./docs/API_ENDPOINTS.md) - Endpoints REST
- [FLUTTER_STRUCTURE.md](./docs/FLUTTER_STRUCTURE.md) - Estructura Flutter
- [MULTI_TENANT.md](./docs/MULTI_TENANT.md) - Arquitectura multi-tenant

### 📝 Resúmenes y Estado
- [PROJECT_COMPLETE.md](./docs/PROJECT_COMPLETE.md) - Resumen completo del proyecto
- [BACKOFFICE_COMPLETE.md](./docs/BACKOFFICE_COMPLETE.md) - Panel de administración web
- [FINAL_SUMMARY.md](./docs/FINAL_SUMMARY.md) - Resumen final del proyecto
- [IMPLEMENTATION_SUMMARY.md](./docs/IMPLEMENTATION_SUMMARY.md) - Resumen de implementación

### 🤝 Contribuir
- [CONTRIBUTING.md](./CONTRIBUTING.md) - Guía de contribución y convenciones de commits
