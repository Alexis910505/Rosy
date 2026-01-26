# Guía de Inicio Rápido

## 📋 Resumen del Proyecto

Has creado la base completa para un sistema de reservas para agencias de belleza con:

✅ **ERD completo** - Diagrama de base de datos con todas las tablas  
✅ **API REST documentada** - Listado completo de endpoints  
✅ **Estructura Flutter** - Organización limpia con GetX  
✅ **Backend NestJS** - Configuración inicial lista  

## 🎯 Decisión Importante: Single-tenant vs Multi-tenant

**Actualmente configurado como Multi-tenant (SaaS)** - Cada agencia tiene su propia cuenta.

Si prefieres **Single-tenant** (una sola agencia), simplemente:
- Elimina la tabla `businesses` y el campo `business_id` de las demás tablas
- Ajusta los endpoints para no requerir `business_id`

## 🚀 Próximos Pasos Recomendados

### 1. Configurar Base de Datos (PostgreSQL)

```bash
# Crear base de datos
createdb beautystyle_db

# O usando psql
psql -U postgres
CREATE DATABASE beautystyle_db;
\q
```

**Crear las tablas:**
```bash
# Ejecutar el script SQL de creación inicial
psql -U postgres -d beautystyle_db -f backend/migrations/001_initial_schema.sql

# O si estás en Windows PowerShell:
psql -U postgres -d beautystyle_db -f backend\migrations\001_initial_schema.sql
```

### 2. Configurar Backend

```bash
cd backend
npm install

# Crear archivo .env (si no existe)
# Editar .env con tus credenciales:
# DB_HOST=localhost
# DB_PORT=5432
# DB_USERNAME=postgres
# DB_PASSWORD=tu_password
# DB_DATABASE=beautystyle_db
# JWT_SECRET=tu-secret-key-super-seguro
# NODE_ENV=development

# Crear usuario Super Admin
npm run create-super-admin admin@beautystyle.com tu-password "Tu Nombre"

# Iniciar servidor
npm run start:dev
```

### 3. Crear Proyecto Flutter

```bash
# Crear proyecto Flutter
flutter create mobile
cd mobile

# Agregar dependencias (ver docs/FLUTTER_STRUCTURE.md)
# Editar pubspec.yaml

# Generar estructura de carpetas según docs/FLUTTER_STRUCTURE.md
```

### 4. Implementar en Orden

#### Fase 1: Backend Base
1. ✅ Crear entidades TypeORM (Business, User, Staff, Service, Appointment)
2. ✅ Implementar AuthModule (JWT)
3. ✅ Implementar UsersModule
4. ✅ Implementar ServicesModule
5. ✅ Implementar AppointmentsModule
6. ✅ **Implementar AvailabilityModule** (el más complejo)

#### Fase 2: Motor de Disponibilidad
Este es el corazón del sistema. Debe considerar:
- Horarios de trabajo del empleado
- Citas ya reservadas
- Bloqueos (time_off)
- Duración del servicio
- Slots de 15 minutos

**Algoritmo sugerido:**
```typescript
1. Obtener horario del empleado para ese día
2. Obtener citas existentes del empleado
3. Obtener bloqueos (time_off) del empleado
4. Generar slots cada 15 min dentro del horario
5. Filtrar slots ocupados
6. Filtrar slots que no tienen duración suficiente
7. Retornar slots disponibles
```

#### Fase 3: Flutter App
1. ✅ Configurar GetX y estructura de carpetas
2. ✅ Crear modelos (User, Service, Appointment)
3. ✅ Configurar API client con Dio
4. ✅ Implementar Auth (Login/Register)
5. ✅ Pantalla de Servicios
6. ✅ Pantalla de Calendario/Disponibilidad
7. ✅ Pantalla de Reservar Cita
8. ✅ Pantalla de Mis Citas

#### Fase 4: Backoffice
1. ✅ CRUD de Servicios
2. ✅ CRUD de Empleados
3. ✅ Gestión de Horarios
4. ✅ Vista de Agenda
5. ✅ Gestión de Citas

## 🔑 Puntos Críticos a Considerar

### 1. Motor de Disponibilidad
- **No lo subestimes**: Es lo más complejo del sistema
- **Prueba casos edge**: Múltiples servicios, solapamiento, cambios de zona horaria
- **Considera timezone**: Si la agencia está en otra zona horaria

### 2. Validaciones de Negocio
- Un cliente no puede reservar dos citas al mismo tiempo
- Un empleado no puede atender dos citas simultáneas
- Respetar tiempo mínimo de cancelación
- Verificar que el empleado atienda ese servicio

### 3. Notificaciones
- Confirmación al crear cita
- Recordatorio 2 horas antes (configurable)
- Notificación de cancelación
- Considera WhatsApp Business API o Twilio

### 4. Multi-tenant
- **Aislamiento de datos**: Siempre filtrar por `business_id`
- **Guards**: Verificar que el usuario pertenezca a la agencia
- **Subdominios**: Considera `agencia1.beautystyle.app` vs `agencia2.beautystyle.app`

## 📊 Métricas de Éxito del MVP

- ✅ Un cliente puede registrarse y reservar una cita
- ✅ El sistema calcula correctamente la disponibilidad
- ✅ Un admin puede ver la agenda del día
- ✅ Un admin puede crear/editar servicios y empleados
- ✅ Las notificaciones se envían correctamente

## 🛠️ Herramientas Recomendadas

### Desarrollo
- **Postman/Insomnia**: Para probar la API
- **DBeaver/TablePlus**: Para gestionar PostgreSQL
- **Flutter DevTools**: Para debug de la app

### Producción
- **Docker**: Para containerizar todo
- **Nginx**: Reverse proxy
- **PM2**: Para Node.js en producción
- **Firebase**: Para push notifications
- **Sentry**: Para error tracking

## 📝 Checklist de Implementación

### Backend
- [ ] Configurar PostgreSQL
- [ ] Crear entidades TypeORM
- [ ] Implementar AuthModule
- [ ] Implementar módulos básicos (Users, Services, Staff)
- [ ] Implementar AppointmentsModule
- [ ] **Implementar AvailabilityModule (crítico)**
- [ ] Agregar validaciones
- [ ] Agregar guards y decorators
- [ ] Configurar interceptores de errores
- [ ] Agregar logging

### Flutter
- [ ] Crear proyecto y estructura
- [ ] Configurar GetX
- [ ] Crear modelos con Freezed
- [ ] Configurar API client
- [ ] Implementar Auth
- [ ] Pantalla de Servicios
- [ ] Pantalla de Calendario
- [ ] Pantalla de Reservar
- [ ] Pantalla de Mis Citas
- [ ] Notificaciones push

### Backoffice
- [ ] CRUD de Servicios
- [ ] CRUD de Empleados
- [ ] Gestión de Horarios
- [ ] Vista de Agenda
- [ ] Gestión de Citas

## 🎓 Recursos Útiles

- [NestJS Docs](https://docs.nestjs.com/)
- [GetX Docs](https://pub.dev/packages/get)
- [TypeORM Docs](https://typeorm.io/)
- [Flutter Docs](https://flutter.dev/docs)

## 💡 Tips Finales

1. **Empieza simple**: Implementa el MVP primero, luego agrega features
2. **Prueba el motor de disponibilidad exhaustivamente**: Es lo más complejo
3. **Usa migraciones**: No uses `synchronize: true` en producción
4. **Documenta la API**: Considera Swagger/OpenAPI
5. **Maneja errores bien**: El usuario debe entender qué pasó
6. **Considera paginación**: Desde el inicio en listados grandes
7. **Cachea lo que puedas**: Servicios, horarios, etc.

## ❓ Preguntas Frecuentes

**¿Puedo cambiar de multi-tenant a single-tenant después?**  
Sí, pero requiere migración de datos. Mejor decidirlo desde el inicio.

**¿Qué pasa si un servicio cambia de precio después de reservar?**  
Guarda el precio en `appointment_services.price` al momento de crear la cita.

**¿Cómo manejo zonas horarias?**  
Guarda todo en UTC en la BD, convierte en el frontend según la zona de la agencia.

**¿Puedo tener servicios que requieren múltiples empleados?**  
Sí, pero requiere ajustar el modelo. Por ahora, cada cita tiene un solo empleado.

---

¡Éxito con el proyecto! 🚀

