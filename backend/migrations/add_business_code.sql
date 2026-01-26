-- Migración: Agregar campo 'code' a la tabla businesses
-- Ejecutar este script en la base de datos PostgreSQL

-- 1. Agregar la columna 'code' (temporalmente nullable para permitir datos existentes)
ALTER TABLE businesses 
ADD COLUMN IF NOT EXISTS code VARCHAR(50);

-- 2. Generar códigos únicos para businesses existentes (si los hay)
-- Basado en el nombre de la agencia, convirtiéndolo a formato slug
UPDATE businesses 
SET code = LOWER(
  REGEXP_REPLACE(
    REGEXP_REPLACE(name, '[^a-zA-Z0-9\s]', '', 'g'), -- Remover caracteres especiales
    '\s+', '-', 'g' -- Reemplazar espacios con guiones
  )
) || '-' || SUBSTRING(id::text, 1, 8) -- Agregar parte del UUID para garantizar unicidad
WHERE code IS NULL;

-- 3. Si hay duplicados, agregar un número secuencial
DO $$
DECLARE
  rec RECORD;
  counter INTEGER;
BEGIN
  FOR rec IN 
    SELECT id, code 
    FROM businesses 
    WHERE code IN (
      SELECT code 
      FROM businesses 
      GROUP BY code 
      HAVING COUNT(*) > 1
    )
  LOOP
    counter := 1;
    WHILE EXISTS (SELECT 1 FROM businesses WHERE code = rec.code || '-' || counter) LOOP
      counter := counter + 1;
    END LOOP;
    UPDATE businesses 
    SET code = rec.code || '-' || counter 
    WHERE id = rec.id;
  END LOOP;
END $$;

-- 4. Hacer la columna NOT NULL y agregar constraint UNIQUE
ALTER TABLE businesses 
ALTER COLUMN code SET NOT NULL;

-- Si ya existe un índice único, esto fallará silenciosamente
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint 
    WHERE conname = 'UQ_businesses_code'
  ) THEN
    ALTER TABLE businesses 
    ADD CONSTRAINT UQ_businesses_code UNIQUE (code);
  END IF;
END $$;

-- 5. Crear índice para búsquedas rápidas
CREATE INDEX IF NOT EXISTS idx_businesses_code ON businesses(code);

-- Verificar que todos los businesses tienen código
SELECT id, name, code FROM businesses WHERE code IS NULL;
-- Si esta consulta devuelve filas, necesitarás asignar códigos manualmente

