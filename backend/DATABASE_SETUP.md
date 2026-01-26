# Configuración de Base de Datos PostgreSQL

## 🗄️ Opción 1: PostgreSQL Local (Recomendado para Desarrollo)

### Windows

#### Instalación

1. **Descargar PostgreSQL:**
   - Ve a https://www.postgresql.org/download/windows/
   - Descarga el instalador de EnterpriseDB
   - Ejecuta el instalador y sigue las instrucciones
   - **Importante**: Recuerda la contraseña que configures para el usuario `postgres`

2. **Verificar instalación:**
   ```powershell
   psql --version
   ```

3. **Iniciar PostgreSQL:**
   - PostgreSQL se inicia automáticamente como servicio en Windows
   - Puedes verificar en "Servicios" (services.msc) que "postgresql-x64-XX" esté ejecutándose

#### Crear Base de Datos

```powershell
# Conectarse a PostgreSQL (usará el usuario por defecto)
psql -U postgres

# O si pide contraseña:
psql -U postgres -W
```

Dentro de psql:
```sql
-- Crear base de datos
CREATE DATABASE rosy_db;

-- Verificar que se creó
\l

-- Salir
\q
```

### macOS

#### Instalación con Homebrew

```bash
# Instalar PostgreSQL
brew install postgresql@15

# Iniciar servicio
brew services start postgresql@15

# Crear base de datos
createdb rosy_db
```

#### Instalación Manual

1. Descargar desde: https://www.postgresql.org/download/macosx/
2. Seguir el instalador
3. Crear base de datos:
```bash
createdb rosy_db
```

### Linux (Ubuntu/Debian)

```bash
# Instalar PostgreSQL
sudo apt update
sudo apt install postgresql postgresql-contrib

# Iniciar servicio
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Cambiar a usuario postgres
sudo -u postgres psql

# Crear base de datos
CREATE DATABASE rosy_db;
\q
```

---

## 🐳 Opción 2: Docker (Más Fácil y Limpio)

### Requisitos
- Docker Desktop instalado: https://www.docker.com/products/docker-desktop

### Ejecutar PostgreSQL con Docker

```bash
# Desde la raíz del proyecto
docker run --name rosy-postgres \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=rosy_db \
  -p 5432:5432 \
  -d postgres:15

# Verificar que está corriendo
docker ps

# Ver logs
docker logs rosy-postgres
```

### Docker Compose (Recomendado)

El archivo `docker-compose.yml` ya está incluido en la carpeta `backend/`. Si necesitas crearlo, aquí está el contenido:

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:15
    container_name: rosy-postgres
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: rosy_db
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  postgres_data:
```

Ejecutar desde la carpeta `backend/`:
```bash
cd backend
docker-compose up -d
```

Detener:
```bash
docker-compose down
```

---

## ⚙️ Configuración del Backend

### 1. Crear archivo `.env`

En `backend/` crea `.env`:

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

### 2. Verificar conexión

```bash
cd backend
npm install
npm run start:dev
```

Si todo está bien, verás:
```
🚀 Server running on http://localhost:3000/v1
```

Y TypeORM creará automáticamente las tablas (porque `synchronize: true` en desarrollo).

---

## 🔍 Verificar Base de Datos

### Con psql

```bash
# Conectarse
psql -U postgres -d rosy_db

# Ver tablas
\dt

# Ver estructura de una tabla
\d businesses

# Salir
\q
```

### Con pgAdmin (GUI)

1. Descargar pgAdmin: https://www.pgadmin.org/download/
2. Instalar y abrir
3. Agregar servidor:
   - Host: localhost
   - Port: 5432
   - Username: postgres
   - Password: (la que configuraste)
4. Navegar a: Servers > PostgreSQL > Databases > rosy_db

---

## 🛠️ Comandos Útiles

### Reiniciar PostgreSQL (Windows)
```powershell
# En PowerShell como Administrador
Restart-Service postgresql-x64-15
```

### Reiniciar PostgreSQL (Linux/macOS)
```bash
sudo systemctl restart postgresql
# o
brew services restart postgresql@15
```

### Ver logs de PostgreSQL
```bash
# Windows (ruta típica)
# C:\Program Files\PostgreSQL\15\data\log\

# Linux
sudo tail -f /var/log/postgresql/postgresql-15-main.log

# macOS
tail -f /usr/local/var/log/postgresql.log
```

### Eliminar y recrear base de datos
```sql
-- Conectarse a postgres
psql -U postgres

-- Eliminar base de datos
DROP DATABASE IF EXISTS rosy_db;

-- Crear nuevamente
CREATE DATABASE rosy_db;
\q
```

---

## 🐛 Troubleshooting

### Error: "password authentication failed"
- Verifica la contraseña en `.env`
- Intenta cambiar la contraseña de postgres:
```sql
ALTER USER postgres PASSWORD 'nueva_contraseña';
```

### Error: "database does not exist"
```sql
CREATE DATABASE rosy_db;
```

### Error: "port 5432 is already in use"
- Otro PostgreSQL está corriendo
- Cambia el puerto en `.env` y en Docker si usas Docker

### Error: "connection refused"
- PostgreSQL no está corriendo
- Inicia el servicio:
  - Windows: Verifica en Servicios
  - Linux: `sudo systemctl start postgresql`
  - macOS: `brew services start postgresql@15`
  - Docker: `docker start rosy-postgres`

---

## 📝 Notas Importantes

1. **En desarrollo**: TypeORM crea las tablas automáticamente (`synchronize: true`)
2. **En producción**: Usa migraciones, NO `synchronize: true`
3. **Backup**: Haz backups regulares de la base de datos
4. **Seguridad**: Cambia las contraseñas por defecto en producción

---

## ✅ Checklist

- [ ] PostgreSQL instalado y corriendo
- [ ] Base de datos `rosy_db` creada
- [ ] Archivo `.env` configurado en `backend/`
- [ ] Backend puede conectarse (verificar con `npm run start:dev`)
- [ ] Tablas creadas automáticamente por TypeORM

¡Listo! Tu base de datos está configurada. 🎉

