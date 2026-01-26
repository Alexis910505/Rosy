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
docker-compose up -d
```

### Opción 2: PostgreSQL Local
Ver guía completa en `backend/DATABASE_SETUP.md`

## 📚 Documentación Completa

- [ERD.md](./docs/ERD.md) - Diagrama de base de datos
- [API_ENDPOINTS.md](./docs/API_ENDPOINTS.md) - Endpoints REST
- [FLUTTER_STRUCTURE.md](./docs/FLUTTER_STRUCTURE.md) - Estructura Flutter
- [MULTI_TENANT.md](./docs/MULTI_TENANT.md) - Arquitectura multi-tenant
- [QUICK_START.md](./docs/QUICK_START.md) - Guía de inicio rápido
- [BACKOFFICE_COMPLETE.md](./BACKOFFICE_COMPLETE.md) - Panel de administración web
- [PROJECT_COMPLETE.md](./PROJECT_COMPLETE.md) - Resumen completo del proyecto

