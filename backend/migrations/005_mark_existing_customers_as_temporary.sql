-- Actualizar todos los clientes existentes como temporales
-- Esto es porque fueron creados desde el backoffice antes de que existiera
-- la funcionalidad de registro desde la app móvil
-- Los clientes que se registren desde la app móvil tendrán is_temporary = false automáticamente

UPDATE users
SET is_temporary = true
WHERE role = 'customer'
  AND is_temporary = false; -- Solo actualizar los que aún no están marcados como temporales

-- Comentario: Los clientes creados desde el backoffice ahora tienen is_temporary = true
-- Los clientes que se registren desde la app móvil tendrán is_temporary = false
