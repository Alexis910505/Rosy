-- Migración para agregar el campo role a la tabla staff
-- Ejecutar este script si la tabla staff ya existe sin el campo role

-- Agregar columna role si no existe
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_name = 'staff' 
        AND column_name = 'role'
    ) THEN
        ALTER TABLE staff 
        ADD COLUMN role VARCHAR(20) DEFAULT 'employee' 
        CHECK (role IN ('admin', 'moderator', 'employee'));
    END IF;
END $$;

