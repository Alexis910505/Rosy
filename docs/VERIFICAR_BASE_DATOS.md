# 🔍 Verificar Conexión a Base de Datos

## 🔴 Problema

El backend funciona pero no muestra los datos que tenías guardados anteriormente.

**Posibles causas:**
- El backend no está conectado a la base de datos
- Está usando una base de datos diferente/vacía
- La base de datos no está corriendo

## ✅ Verificaciones

### 1. Verificar que PostgreSQL Está Corriendo

#### Opción A: Con Docker (si usas Docker)

```powershell
docker ps
```

Deberías ver un contenedor de PostgreSQL corriendo.

Si no está corriendo:
```powershell
cd C:\Proyectos\rosy\backend
docker-compose up -d
```

#### Opción B: PostgreSQL Instalado Localmente

```powershell
# Verificar servicio de PostgreSQL
Get-Service | Where-Object {$_.Name -like "*postgres*"}
```

O verifica en Servicios de Windows:
- Presiona `Win + R`
- Escribe: `services.msc`
- Busca "PostgreSQL"

### 2. Verificar Variables de Entorno del Backend

El backend necesita estas variables para conectarse a la base de datos:

```env
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=tu-password
DB_DATABASE=rosy_db
```

**Verifica el archivo `.env` en `backend/`:**

```powershell
cd C:\Proyectos\rosy\backend
cat .env
```

O si no existe, créalo con:
```env
# Database
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=postgres
DB_DATABASE=rosy_db

# JWT
JWT_SECRET=your-secret-key-change-in-production
JWT_EXPIRES_IN=7d

# App
PORT=3000
NODE_ENV=development
```

### 3. Verificar que la Base de Datos Existe

```powershell
# Conectarse a PostgreSQL
psql -U postgres -l
```

O si tienes pgAdmin, verifica que existe la base de datos `rosy_db`.

### 4. Verificar Logs del Backend

Cuando inicias el backend, deberías ver en los logs si se conecta a la base de datos:

```powershell
cd C:\Proyectos\rosy\backend
npm run start:dev
```

Busca mensajes como:
- "Database connection established"
- O errores de conexión

### 5. Verificar Datos en la Base de Datos

```powershell
# Conectarse a la base de datos
psql -U postgres -d rosy_db

# Ver tablas
\dt

# Ver usuarios (ejemplo)
SELECT * FROM users;

# Salir
\q
```

## 🔧 Soluciones

### Solución 1: Iniciar Base de Datos con Docker

Si usas Docker:

```powershell
cd C:\Proyectos\rosy\backend
docker-compose up -d
```

Esto iniciará PostgreSQL en el puerto 5432.

### Solución 2: Verificar Configuración

1. **Verifica el archivo `.env`** en `backend/`
2. **Asegúrate de que las credenciales sean correctas**
3. **Verifica que la base de datos existe:**
   ```sql
   CREATE DATABASE rosy_db;
   ```

### Solución 3: Verificar que Está Usando la Base de Datos Correcta

El backend puede estar usando una base de datos diferente. Verifica:

1. **Nombre de la base de datos en `.env`:**
   - Debería ser: `rosy_db` o `beautystyle_db`
   - Verifica cuál es el nombre correcto

2. **Verifica en el código:**
   - `backend/src/app.module.ts` tiene el nombre por defecto

### Solución 4: Migrar Datos (Si Tienes Backup)

Si tienes datos en otra base de datos:

1. **Exportar de la base de datos anterior:**
   ```powershell
   pg_dump -U postgres -d nombre_db_anterior > backup.sql
   ```

2. **Importar a la nueva:**
   ```powershell
   psql -U postgres -d rosy_db < backup.sql
   ```

## 📋 Checklist

- [ ] PostgreSQL está corriendo
- [ ] Archivo `.env` existe en `backend/`
- [ ] Variables de entorno configuradas correctamente
- [ ] Base de datos `rosy_db` existe
- [ ] Backend se conecta a la base de datos (sin errores en logs)
- [ ] Hay datos en la base de datos

## 🆘 Si Aún No Funciona

1. **Revisa los logs del backend** - ¿hay errores de conexión?
2. **Verifica que PostgreSQL esté en el puerto 5432**
3. **Verifica las credenciales** (usuario/contraseña)
4. **Verifica que la base de datos tenga datos**

## 📚 Más Información

- [DATABASE_SETUP.md](../backend/DATABASE_SETUP.md) - Guía completa de base de datos
- [CONEXION_POSTGRESQL.md](../backend/CONEXION_POSTGRESQL.md) - Cómo conectar a PostgreSQL
