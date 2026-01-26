# 🔍 Recuperar Datos de la Base de Datos

## 🔴 Problema

El backend funciona pero no muestra los datos que tenías guardados anteriormente.

## ✅ Verificaciones

### 1. Verificar que PostgreSQL Está Corriendo

Ya verificamos que tienes Docker con PostgreSQL:
```powershell
docker ps
```

Deberías ver: `rosy-postgres`

### 2. Verificar qué Base de Datos Está Usando el Backend

Tu `.env` tiene:
```
DB_DATABASE=rosy_db
```

El backend se conecta a `rosy_db`. Verifica si esta base de datos tiene datos.

### 3. Verificar Datos en la Base de Datos

```powershell
# Conectarse a PostgreSQL en Docker
docker exec -it rosy-postgres psql -U postgres -d rosy_db

# Ver tablas
\dt

# Ver usuarios (ejemplo)
SELECT COUNT(*) FROM users;

# Ver businesses (ejemplo)
SELECT COUNT(*) FROM businesses;

# Salir
\q
```

### 4. Verificar si Hay Otra Base de Datos con los Datos

```powershell
# Listar todas las bases de datos
docker exec -it rosy-postgres psql -U postgres -c "\l"
```

Busca si hay otra base de datos como:
- `beautystyle_db`
- `rosy_db_old`
- O cualquier otra

## 🔧 Soluciones

### Solución 1: Los Datos Están en Otra Base de Datos

Si encontraste otra base de datos con los datos:

1. **Exportar de la base de datos anterior:**
   ```powershell
   docker exec -it rosy-postgres pg_dump -U postgres -d nombre_db_anterior > backup.sql
   ```

2. **Importar a rosy_db:**
   ```powershell
   docker exec -i rosy-postgres psql -U postgres -d rosy_db < backup.sql
   ```

### Solución 2: Cambiar el Backend para Usar Otra Base de Datos

Si los datos están en otra base de datos (ejemplo: `beautystyle_db`):

1. **Edita `backend/.env`:**
   ```env
   DB_DATABASE=beautystyle_db  # Cambia a la base de datos correcta
   ```

2. **Reinicia el backend:**
   ```powershell
   # Detén el backend (Ctrl+C)
   # Reinicia
   cd backend
   npm run start:dev
   ```

### Solución 3: La Base de Datos Está Vacía

Si `rosy_db` está vacía, puede ser que:
- Es una base de datos nueva
- Los datos se perdieron
- Necesitas restaurar desde un backup

**Si tienes un backup:**
```powershell
docker exec -i rosy-postgres psql -U postgres -d rosy_db < tu-backup.sql
```

### Solución 4: Verificar Logs del Backend

Cuando inicias el backend, revisa los logs para ver:
- Si se conecta a la base de datos
- Si hay errores
- Qué base de datos está usando

```powershell
cd backend
npm run start:dev
```

Busca mensajes como:
- "Database connection established"
- "Connected to database"
- O errores de conexión

## 📋 Pasos Recomendados

1. **Verifica qué base de datos tiene datos:**
   ```powershell
   docker exec -it rosy-postgres psql -U postgres -c "\l"
   ```

2. **Para cada base de datos, verifica si tiene datos:**
   ```powershell
   docker exec -it rosy-postgres psql -U postgres -d nombre_db -c "SELECT COUNT(*) FROM users;"
   ```

3. **Si encuentras la base de datos con datos:**
   - Opción A: Cambia `DB_DATABASE` en `.env` a esa base de datos
   - Opción B: Exporta e importa los datos a `rosy_db`

4. **Reinicia el backend** después de cambiar

## 🆘 Si No Encuentras los Datos

1. **Verifica si hay backups:**
   - Busca archivos `.sql` o `.dump` en tu computadora
   - Verifica si tienes backups en otro lugar

2. **Verifica si los datos están en otro servidor:**
   - ¿Usabas otra base de datos antes?
   - ¿Los datos estaban en producción?

3. **Si no hay backup:**
   - Los datos pueden haberse perdido
   - Necesitarás recrearlos

## ✅ Resumen

**Para recuperar tus datos:**
1. Verifica qué base de datos tiene los datos
2. Cambia `DB_DATABASE` en `.env` a esa base de datos
3. O exporta/importa los datos a `rosy_db`
4. Reinicia el backend
