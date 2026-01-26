# API REST - Endpoints Completos

Base URL: `https://api.beautystyle.app/v1`

Autenticación: Bearer Token (JWT) en header `Authorization: Bearer <token>`

## 🔐 Autenticación

### Cliente (User)
```
GET    /auth/business/:code        # Buscar agencia por código
POST   /auth/register              # Registro (requiere business_code)
POST   /auth/login                 # Login (detecta agencia automáticamente)
POST   /auth/logout
POST   /auth/refresh-token
POST   /auth/forgot-password
POST   /auth/reset-password
GET    /auth/me
PUT    /auth/me
```

**POST /auth/register**
```json
{
  "business_code": "maria-salon",  // Código de la agencia (requerido)
  "name": "Juan Pérez",
  "email": "juan@example.com",     // Opcional (email o phone)
  "phone": "+1234567890",           // Opcional (email o phone)
  "password": "secure123"
}
```

**POST /auth/login**
```json
{
  "email": "juan@example.com",     // Opcional (email o phone)
  "phone": "+1234567890",           // Opcional (email o phone)
  "password": "secure123"
}
```
*Nota: El sistema detecta automáticamente la agencia del usuario, no es necesario especificar business_id.*

**GET /auth/business/:code**
```json
{
  "id": "uuid",
  "name": "Salón de Belleza María",
  "code": "maria-salon",
  "email": "maria@salon.com",
  "phone": "+1234567890",
  "logo_url": "https://..."
}
```

### Empleado/Admin (Staff)
```
POST   /auth/staff/login           # Login (requiere business_code)
POST   /auth/staff/logout
POST   /auth/staff/refresh-token
GET    /auth/staff/me
```

**POST /auth/staff/login**
```json
{
  "email": "maria@salon.com",
  "password": "secure123",
  "business_code": "maria-salon"   // Código de la agencia
}
```

---

## 👤 Usuarios (Clientes)

```
GET    /users/me
PUT    /users/me
DELETE /users/me
GET    /users/me/appointments
GET    /users/me/notifications
PUT    /users/me/notifications/:id/read
```

---

## 🏢 Servicios

```
GET    /services
GET    /services/:id
GET    /services/categories
```

**Filtros disponibles:**
- `?category=uñas` - Filtrar por categoría
- `?active=true` - Solo servicios activos

**Respuesta ejemplo:**
```json
{
  "data": [
    {
      "id": "uuid",
      "name": "Manicure",
      "description": "Arreglo de uñas",
      "price": 25.00,
      "duration_min": 60,
      "category": "uñas",
      "image_url": "https://...",
      "is_active": true
    }
  ],
  "meta": {
    "total": 10,
    "page": 1,
    "limit": 20
  }
}
```

---

## 👨‍💼 Empleados (Staff)

### Cliente
```
GET    /staff
GET    /staff/:id
GET    /staff/:id/services
GET    /staff/:id/availability
```

**GET /staff/:id/availability**
- Query params: `?date=2024-01-15&service_id=uuid`
- Retorna slots disponibles para ese empleado en esa fecha

### Admin
```
GET    /admin/staff
GET    /admin/staff/:id
POST   /admin/staff
PUT    /admin/staff/:id
DELETE /admin/staff/:id
GET    /admin/staff/:id/working-hours
PUT    /admin/staff/:id/working-hours
```

---

## 📅 Disponibilidad

```
GET    /availability
```

**Query params:**
- `date=2024-01-15` (requerido)
- `service_id=uuid` (requerido)
- `staff_id=uuid` (opcional - filtrar por empleado)
- `duration_min=60` (opcional - si no se pasa service_id)

**Respuesta:**
```json
{
  "data": {
    "date": "2024-01-15",
    "service_id": "uuid",
    "slots": [
      {
        "start_time": "09:00",
        "end_time": "10:00",
        "staff_id": "uuid",
        "staff_name": "María",
        "available": true
      },
      {
        "start_time": "10:00",
        "end_time": "11:00",
        "staff_id": "uuid",
        "staff_name": "María",
        "available": true
      },
      {
        "start_time": "11:00",
        "end_time": "12:00",
        "staff_id": "uuid",
        "staff_name": "María",
        "available": false,
        "reason": "Ya hay una cita"
      }
    ]
  }
}
```

---

## 📆 Citas (Appointments)

### Cliente
```
GET    /appointments
GET    /appointments/:id
POST   /appointments
PUT    /appointments/:id/cancel
GET    /appointments/upcoming
GET    /appointments/history
```

**POST /appointments**
```json
{
  "staff_id": "uuid",
  "location_id": "uuid", // opcional
  "date": "2024-01-15",
  "start_time": "10:00",
  "service_ids": ["uuid1", "uuid2"], // Puede ser múltiple
  "notes": "Cita de prueba"
}
```

**Respuesta:**
```json
{
  "data": {
    "id": "uuid",
    "date": "2024-01-15",
    "start_time": "10:00",
    "end_time": "11:30",
    "status": "pending",
    "total_price": 50.00,
    "staff": {
      "id": "uuid",
      "name": "María"
    },
    "services": [
      {
        "id": "uuid",
        "name": "Manicure",
        "price": 25.00,
        "duration_min": 60
      }
    ],
    "created_at": "2024-01-10T10:00:00Z"
  }
}
```

### Admin
```
GET    /admin/appointments
GET    /admin/appointments/:id
PUT    /admin/appointments/:id/status
PUT    /admin/appointments/:id
DELETE /admin/appointments/:id
GET    /admin/appointments/calendar
```

**GET /admin/appointments/calendar**
- Query params: `?date=2024-01-15` o `?start_date=2024-01-15&end_date=2024-01-21`
- Retorna citas agrupadas por día

**PUT /admin/appointments/:id/status**
```json
{
  "status": "confirmed" // pending, confirmed, completed, cancelled
}
```

---

## 🕐 Horarios de Trabajo

### Admin
```
GET    /admin/staff/:staff_id/working-hours
PUT    /admin/staff/:staff_id/working-hours
```

**PUT /admin/staff/:staff_id/working-hours**
```json
{
  "working_hours": [
    {
      "day_of_week": 1, // 0=Domingo, 1=Lunes, ..., 6=Sábado
      "start_time": "09:00",
      "end_time": "18:00",
      "is_active": true
    },
    {
      "day_of_week": 2,
      "start_time": "09:00",
      "end_time": "18:00",
      "is_active": true
    }
    // ... resto de días
  ]
}
```

---

## 🚫 Bloqueos (Time Off)

### Admin
```
GET    /admin/time-offs
GET    /admin/time-offs/:id
POST   /admin/time-offs
PUT    /admin/time-offs/:id
DELETE /admin/time-offs/:id
```

**POST /admin/time-offs**
```json
{
  "staff_id": "uuid",
  "start_date": "2024-01-20",
  "end_date": "2024-01-25",
  "start_time": "09:00", // opcional - para bloqueos parciales
  "end_time": "12:00",   // opcional - para bloqueos parciales
  "reason": "Vacaciones",
  "type": "vacation" // vacation, break, unavailable
}
```

---

## 📍 Sucursales (Locations)

### Cliente
```
GET    /locations
GET    /locations/:id
```

### Admin
```
GET    /admin/locations
GET    /admin/locations/:id
POST   /admin/locations
PUT    /admin/locations/:id
DELETE /admin/locations/:id
```

---

## 🔔 Notificaciones

### Cliente
```
GET    /notifications
GET    /notifications/:id
PUT    /notifications/:id/read
PUT    /notifications/read-all
GET    /notifications/unread-count
```

---

## 📊 Analytics (Admin)

```
GET    /admin/analytics/overview
GET    /admin/analytics/revenue
GET    /admin/analytics/appointments
GET    /admin/analytics/staff-performance
```

**GET /admin/analytics/overview**
- Query params: `?start_date=2024-01-01&end_date=2024-01-31`
- Retorna resumen general

**GET /admin/analytics/revenue**
- Query params: `?start_date=2024-01-01&end_date=2024-01-31&group_by=day|week|month`
- Retorna ingresos por período

**GET /admin/analytics/staff-performance**
- Query params: `?start_date=2024-01-01&end_date=2024-01-31`
- Retorna estadísticas por empleado

---

## 🏢 Business (Agencia)

### Admin
```
GET    /admin/business
PUT    /admin/business
GET    /admin/business/settings
PUT    /admin/business/settings
```

**PUT /admin/business/settings**
```json
{
  "slot_interval_minutes": 15,
  "advance_booking_days": 30,
  "cancellation_hours": 24,
  "reminder_hours_before": 2,
  "timezone": "America/Mexico_City"
}
```

---

## 📝 Códigos de Estado HTTP

- `200 OK` - Éxito
- `201 Created` - Recurso creado
- `400 Bad Request` - Error de validación
- `401 Unauthorized` - No autenticado
- `403 Forbidden` - Sin permisos
- `404 Not Found` - Recurso no encontrado
- `409 Conflict` - Conflicto (ej: slot ya ocupado)
- `422 Unprocessable Entity` - Error de negocio
- `500 Internal Server Error` - Error del servidor

---

## 🔒 Validaciones Importantes

### Al crear una cita:
1. Verificar que el slot esté disponible
2. Verificar que el empleado tenga horario ese día
3. Verificar que no haya bloqueos (time_off)
4. Verificar que la duración total de servicios quepa en el slot
5. Verificar que el empleado atienda esos servicios

### Al consultar disponibilidad:
1. Considerar horarios de trabajo del empleado
2. Excluir citas ya reservadas
3. Excluir bloqueos (time_off)
4. Calcular slots según duración del servicio
5. Respetar intervalo de slots (ej: 15 min)

---

## 📦 Respuestas Estándar

### Éxito con datos
```json
{
  "data": { ... },
  "meta": {
    "total": 100,
    "page": 1,
    "limit": 20
  }
}
```

### Error
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "El slot seleccionado no está disponible",
    "details": {
      "field": "start_time",
      "reason": "Ya hay una cita en ese horario"
    }
  }
}
```

---

## 🔄 Webhooks (Futuro)

```
POST   /webhooks/appointment-created
POST   /webhooks/appointment-cancelled
POST   /webhooks/appointment-reminder
```

