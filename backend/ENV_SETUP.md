# Configuración de Variables de Entorno

## Crear archivo .env

Copia este contenido a `backend/.env`:

```env
# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=postgres
DB_DATABASE=beautystyle_db

# JWT Configuration
JWT_SECRET=your-secret-key-change-in-production
JWT_EXPIRES_IN=7d

# Application Configuration
PORT=3000
NODE_ENV=development

# CORS Configuration
# URLs permitidas separadas por comas
# Ejemplo: ALLOWED_ORIGINS=http://localhost:3000,https://your-app.vercel.app
ALLOWED_ORIGINS=
```

## Variables Requeridas

### Base de Datos
- `DB_HOST`: Host de PostgreSQL (default: localhost)
- `DB_PORT`: Puerto de PostgreSQL (default: 5432)
- `DB_USERNAME`: Usuario de PostgreSQL (default: postgres)
- `DB_PASSWORD`: Contraseña de PostgreSQL (default: postgres)
- `DB_DATABASE`: Nombre de la base de datos (default: beautystyle_db)

### JWT
- `JWT_SECRET`: Secret para firmar tokens JWT (⚠️ cambiar en producción)
- `JWT_EXPIRES_IN`: Tiempo de expiración del token (default: 7d)

### Aplicación
- `PORT`: Puerto del servidor (default: 3000)
- `NODE_ENV`: Entorno de ejecución (development/production)

### CORS
- `ALLOWED_ORIGINS`: URLs permitidas separadas por comas (opcional)

## Generar JWT_SECRET

Para generar un secret seguro:

```bash
# Linux/macOS
openssl rand -base64 32

# Windows (PowerShell)
[Convert]::ToBase64String((1..32 | ForEach-Object { Get-Random -Minimum 0 -Maximum 256 }))
```

## Notas Importantes

⚠️ **NUNCA** subas el archivo `.env` al repositorio. Está en `.gitignore` por seguridad.

Para producción, configura estas variables en tu plataforma de hosting:
- Railway: Variables de entorno en el dashboard
- Render: Variables de entorno en el dashboard
- Vercel: Variables de entorno en el dashboard
