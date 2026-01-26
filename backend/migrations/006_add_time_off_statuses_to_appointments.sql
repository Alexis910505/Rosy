-- Agregar estados de time-off al enum de appointments
-- PostgreSQL requiere recrear el enum para agregar valores

-- 1. Crear nuevo enum con todos los valores
DO $$ 
BEGIN
    -- Verificar si el tipo ya existe y tiene los nuevos valores
    IF NOT EXISTS (
        SELECT 1 FROM pg_enum 
        WHERE enumlabel = 'vacation' 
        AND enumtypid = (SELECT oid FROM pg_type WHERE typname = 'appointmentstatus')
    ) THEN
        -- Agregar los nuevos valores al enum existente
        ALTER TYPE appointmentstatus ADD VALUE IF NOT EXISTS 'vacation';
        ALTER TYPE appointmentstatus ADD VALUE IF NOT EXISTS 'break';
        ALTER TYPE appointmentstatus ADD VALUE IF NOT EXISTS 'unavailable';
    END IF;
END $$;
