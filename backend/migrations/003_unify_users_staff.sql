-- Migración para unificar las tablas users y staff en una sola tabla users
-- Este script migra todos los datos de staff a users y actualiza las referencias

BEGIN;

-- Paso 1: Agregar columna photo_url a users si no existe
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS photo_url TEXT;

-- Paso 2: Migrar datos de staff a users
-- Insertar todos los registros de staff en users (evitando duplicados por email)
INSERT INTO users (
    id,
    business_id,
    email,
    phone,
    name,
    password_hash,
    role,
    photo_url,
    is_active,
    created_at,
    updated_at
)
SELECT 
    id,
    business_id,
    email,
    phone,
    name,
    password_hash,
    role, -- admin, moderator, employee
    photo_url,
    is_active,
    created_at,
    updated_at
FROM staff
WHERE NOT EXISTS (
    SELECT 1 FROM users WHERE users.email = staff.email AND users.business_id = staff.business_id
)
ON CONFLICT DO NOTHING;

-- Paso 3: Actualizar appointments: cambiar staff_id a provider_user_id
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'appointments' AND column_name = 'staff_id') THEN
        ALTER TABLE appointments RENAME COLUMN staff_id TO provider_user_id;
    END IF;
END $$;

-- Actualizar el índice
DROP INDEX IF EXISTS idx_appointments_staff_date;
CREATE INDEX IF NOT EXISTS idx_appointments_provider_date ON appointments(provider_user_id, date);

-- Paso 4: Actualizar working_hours: cambiar staff_id a user_id
-- Renombrar la columna staff_id a user_id
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'working_hours' AND column_name = 'staff_id') THEN
        ALTER TABLE working_hours RENAME COLUMN staff_id TO user_id;
    END IF;
END $$;

-- Actualizar el índice
DROP INDEX IF EXISTS idx_working_hours_staff;
CREATE INDEX IF NOT EXISTS idx_working_hours_user ON working_hours(user_id);

-- Actualizar la restricción unique
ALTER TABLE working_hours
DROP CONSTRAINT IF EXISTS working_hours_staff_id_day_of_week_key;
ALTER TABLE working_hours
ADD CONSTRAINT working_hours_user_id_day_of_week_key UNIQUE (user_id, day_of_week);

-- Paso 5: Actualizar time_offs: cambiar staff_id a user_id
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'time_offs' AND column_name = 'staff_id') THEN
        ALTER TABLE time_offs RENAME COLUMN staff_id TO user_id;
    END IF;
END $$;

-- Actualizar el índice
DROP INDEX IF EXISTS idx_time_offs_staff_date;
CREATE INDEX IF NOT EXISTS idx_time_offs_user_date ON time_offs(user_id, start_date, end_date);

-- Paso 6: Actualizar staff_services: cambiar staff_id a user_id
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns 
               WHERE table_name = 'staff_services' AND column_name = 'staff_id') THEN
        ALTER TABLE staff_services RENAME COLUMN staff_id TO user_id;
    END IF;
END $$;

-- Actualizar la restricción unique
ALTER TABLE staff_services
DROP CONSTRAINT IF EXISTS staff_services_staff_id_service_id_key;
ALTER TABLE staff_services
ADD CONSTRAINT staff_services_user_id_service_id_key UNIQUE (user_id, service_id);

-- Paso 7: Ya se hizo en el Paso 3

-- Paso 8: Eliminar la tabla staff (después de migrar todo)
-- Primero eliminar las relaciones
-- Las relaciones ya fueron actualizadas arriba, así que podemos eliminar la tabla
DROP TABLE IF EXISTS staff CASCADE;

COMMIT;

-- Verificación: Mostrar resumen
SELECT 
    'Usuarios totales' as tipo,
    COUNT(*) as cantidad
FROM users
UNION ALL
SELECT 
    'Por rol: ' || role,
    COUNT(*)
FROM users
GROUP BY role
ORDER BY tipo;

