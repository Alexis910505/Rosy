-- Agregar campo is_temporary a la tabla users
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS is_temporary BOOLEAN DEFAULT false;

-- Actualizar índice único para excluir usuarios temporales de la restricción
-- Los usuarios temporales pueden tener emails/teléfonos duplicados
DROP INDEX IF EXISTS idx_users_business_email;
DROP INDEX IF EXISTS idx_users_business_phone;

-- Recrear índices únicos excluyendo usuarios temporales
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_business_email 
    ON users(business_id, email) 
    WHERE business_id IS NOT NULL AND is_temporary = false;

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_business_phone 
    ON users(business_id, phone) 
    WHERE business_id IS NOT NULL AND is_temporary = false;

-- Comentario explicativo
COMMENT ON COLUMN users.is_temporary IS 'Indica si el usuario fue creado temporalmente por un empleado (true) o se registró en la app (false)';
