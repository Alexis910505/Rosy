# ERD - Diagrama de Base de Datos

## Modelo Relacional Completo

### Diagrama de Entidades

```
┌─────────────────┐
│    Business     │ (Agencia - Multi-tenant)
├─────────────────┤
│ id (PK)         │
│ name            │
│ email           │
│ code (UNIQUE)   │ ← Código único amigable (ej: "maria-salon")
│ phone           │
│ address         │
│ logo_url        │
│ settings (JSON) │
│ created_at      │
│ updated_at      │
└────────┬────────┘
         │
         │ 1:N
         │
         ├──────────────────┬──────────────────┐
         │                  │                  │
         ▼                  ▼                  ▼
┌──────────────┐   ┌──────────────┐   ┌──────────────┐
│    User      │   │    Staff     │   │   Location   │
├──────────────┤   ├──────────────┤   ├──────────────┤
│ id (PK)      │   │ id (PK)      │   │ id (PK)      │
│ business_id  │   │ business_id  │   │ business_id  │
│ email        │   │ email        │   │ name         │
│ phone        │   │ phone        │   │ address      │
│ name         │   │ name         │   │ phone        │
│ password     │   │ password     │   │ is_active    │
│ role         │   │ photo_url    │   │ created_at   │
│ is_active    │   │ is_active    │   │ updated_at   │
│ created_at   │   │ created_at   │   └──────────────┘
│ updated_at   │   │ updated_at   │
└──────┬───────┘   └──────┬───────┘
       │                  │
       │                  │
       │ 1:N              │ 1:N
       │                  │
       ▼                  ▼
┌──────────────┐   ┌──────────────┐
│ Appointment  │   │ WorkingHours │
├──────────────┤   ├──────────────┤
│ id (PK)      │   │ id (PK)      │
│ business_id  │   │ staff_id     │
│ user_id      │   │ day_of_week  │
│ staff_id     │   │ start_time   │
│ location_id  │   │ end_time     │
│ date         │   │ is_active    │
│ start_time   │   │ created_at   │
│ end_time     │   │ updated_at   │
│ status       │   └──────────────┘
│ total_price  │
│ notes        │
│ created_at   │
│ updated_at   │
└──────┬───────┘
       │
       │ N:M
       │
       ▼
┌──────────────────────┐
│ AppointmentService   │ (Tabla intermedia)
├──────────────────────┤
│ id (PK)              │
│ appointment_id (FK)  │
│ service_id (FK)      │
│ price                │
│ duration_minutes     │
│ created_at          │
└──────────┬───────────┘
           │
           │ N:1
           │
           ▼
┌──────────────┐
│   Service    │
├──────────────┤
│ id (PK)      │
│ business_id  │
│ name         │
│ description  │
│ price        │
│ duration_min │
│ category     │
│ image_url    │
│ is_active    │
│ created_at   │
│ updated_at   │
└──────┬───────┘
       │
       │ N:M
       │
       ▼
┌──────────────────────┐
│   StaffService       │ (Qué empleado atiende qué servicio)
├──────────────────────┤
│ id (PK)              │
│ staff_id (FK)        │
│ service_id (FK)      │
│ created_at          │
└──────────────────────┘

┌──────────────┐
│   TimeOff    │ (Bloqueos: vacaciones, breaks)
├──────────────┤
│ id (PK)      │
│ business_id  │
│ staff_id     │
│ start_date   │
│ end_date     │
│ start_time   │
│ end_time     │
│ reason       │
│ type         │ (vacation, break, unavailable)
│ created_at   │
│ updated_at   │
└──────────────┘

┌──────────────┐
│ Notification │ (Notificaciones enviadas)
├──────────────┤
│ id (PK)      │
│ user_id      │
│ type         │ (appointment_created, reminder, cancelled)
│ title        │
│ message      │
│ appointment_id│
│ sent_at      │
│ read_at      │
│ created_at   │
└──────────────┘
```

## Esquema SQL (PostgreSQL)

```sql
-- Tabla de Agencias (Multi-tenant)
CREATE TABLE businesses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,  -- Código único amigable (ej: "maria-salon")
    phone VARCHAR(50),
    address TEXT,
    logo_url TEXT,
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Usuarios (Clientes)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    email VARCHAR(255),
    phone VARCHAR(50),
    name VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'customer', -- customer, admin
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(business_id, email),
    UNIQUE(business_id, phone)
);

-- Tabla de Empleados
CREATE TABLE staff (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    name VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    photo_url TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(business_id, email)
);

-- Tabla de Sucursales (Opcional)
CREATE TABLE locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    address TEXT,
    phone VARCHAR(50),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Servicios
CREATE TABLE services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    duration_min INTEGER NOT NULL, -- Duración en minutos
    category VARCHAR(100), -- uñas, pelo, cejas, etc.
    image_url TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Horarios de Trabajo (por empleado)
CREATE TABLE working_hours (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    staff_id UUID REFERENCES staff(id) ON DELETE CASCADE,
    day_of_week INTEGER NOT NULL, -- 0=Domingo, 1=Lunes, ..., 6=Sábado
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(staff_id, day_of_week)
);

-- Tabla de Bloqueos (vacaciones, breaks)
CREATE TABLE time_offs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    staff_id UUID REFERENCES staff(id) ON DELETE CASCADE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    start_time TIME, -- Opcional: para bloqueos parciales del día
    end_time TIME,   -- Opcional: para bloqueos parciales del día
    reason TEXT,
    type VARCHAR(50) NOT NULL, -- vacation, break, unavailable
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Citas
CREATE TABLE appointments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    staff_id UUID REFERENCES staff(id) ON DELETE SET NULL,
    location_id UUID REFERENCES locations(id) ON DELETE SET NULL,
    date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status VARCHAR(50) DEFAULT 'pending', -- pending, confirmed, completed, cancelled
    total_price DECIMAL(10, 2) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla intermedia: Servicios de una Cita
CREATE TABLE appointment_services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    appointment_id UUID REFERENCES appointments(id) ON DELETE CASCADE,
    service_id UUID REFERENCES services(id) ON DELETE CASCADE,
    price DECIMAL(10, 2) NOT NULL,
    duration_minutes INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(appointment_id, service_id)
);

-- Tabla intermedia: Qué empleado atiende qué servicio
CREATE TABLE staff_services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    staff_id UUID REFERENCES staff(id) ON DELETE CASCADE,
    service_id UUID REFERENCES services(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(staff_id, service_id)
);

-- Tabla de Notificaciones
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL, -- appointment_created, reminder, cancelled, etc.
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    appointment_id UUID REFERENCES appointments(id) ON DELETE SET NULL,
    sent_at TIMESTAMP,
    read_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Índices para mejorar performance
CREATE INDEX idx_appointments_business_date ON appointments(business_id, date);
CREATE INDEX idx_appointments_staff_date ON appointments(staff_id, date);
CREATE INDEX idx_appointments_user ON appointments(user_id);
CREATE INDEX idx_working_hours_staff ON working_hours(staff_id);
CREATE INDEX idx_time_offs_staff_date ON time_offs(staff_id, start_date, end_date);
CREATE INDEX idx_services_business ON services(business_id);
CREATE INDEX idx_staff_business ON staff(business_id);
```

## Relaciones Clave

1. **Business** → **Users, Staff, Services, Locations** (1:N)
2. **User** → **Appointments** (1:N)
3. **Staff** → **Appointments, WorkingHours, TimeOffs** (1:N)
4. **Service** → **AppointmentServices, StaffServices** (1:N)
5. **Appointment** → **AppointmentServices** (1:N)
6. **Staff** ↔ **Service** (N:M a través de StaffServices)

## Estados de Cita

- `pending`: Cita creada, pendiente de confirmación
- `confirmed`: Cita confirmada
- `completed`: Cita completada
- `cancelled`: Cita cancelada

## Tipos de Bloqueo (TimeOff)

- `vacation`: Vacaciones
- `break`: Descanso/break
- `unavailable`: No disponible

## Notas Importantes

1. **Multi-tenant**: Todas las tablas principales tienen `business_id` para aislar datos por agencia.
2. **Duración de Servicios**: Se almacena en minutos para facilitar cálculos de disponibilidad.
3. **Slots**: El sistema calcula disponibilidad en slots de 15 minutos (configurable).
4. **Horarios**: Los `working_hours` definen la disponibilidad base por día de la semana.
5. **Bloqueos**: Los `time_offs` pueden ser completos (todo el día) o parciales (rango de horas).

