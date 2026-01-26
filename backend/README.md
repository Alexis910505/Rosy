# Backend - NestJS API

API REST para el sistema de reservas Rosy.

## 📥 Clonar Solo Esta Carpeta

Si solo trabajas en el backend, puedes clonar únicamente esta carpeta:

```bash
# Crear un directorio vacío
mkdir rosy-backend
cd rosy-backend

# Inicializar git
git init

# Agregar el remote
git remote add origin https://github.com/Alexis910505/beautystyle.git

# Habilitar sparse checkout
git config core.sparseCheckout true

# Especificar qué carpetas incluir
echo "backend/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
echo "docker-compose.yml" >> .git/info/sparse-checkout
echo ".gitignore" >> .git/info/sparse-checkout
echo "README.md" >> .git/info/sparse-checkout

# Clonar solo lo especificado
git pull origin master
```

O simplemente clona el repositorio completo y trabaja solo en la carpeta `backend/`.

## 🚀 Tecnologías

- **Framework**: NestJS
- **Base de Datos**: PostgreSQL
- **ORM**: TypeORM
- **Autenticación**: JWT
- **Validación**: class-validator, class-transformer

## 📁 Estructura del Proyecto

```
backend/
├── src/
│   ├── main.ts
│   ├── app.module.ts
│   ├── common/
│   │   ├── decorators/
│   │   ├── filters/
│   │   ├── guards/
│   │   ├── interceptors/
│   │   └── pipes/
│   ├── config/
│   │   └── database.config.ts
│   ├── modules/
│   │   ├── auth/
│   │   │   ├── auth.module.ts
│   │   │   ├── auth.controller.ts
│   │   │   ├── auth.service.ts
│   │   │   ├── strategies/
│   │   │   └── dto/
│   │   ├── users/
│   │   ├── staff/
│   │   ├── services/
│   │   ├── appointments/
│   │   ├── availability/
│   │   ├── working-hours/
│   │   ├── time-offs/
│   │   └── notifications/
│   └── entities/
│       ├── business.entity.ts
│       ├── user.entity.ts
│       ├── staff.entity.ts
│       ├── service.entity.ts
│       ├── appointment.entity.ts
│       └── ...
└── package.json
```

## 🛠️ Instalación

```bash
cd backend
npm install
```

## ⚙️ Configuración

Crear archivo `.env`:

```env
# Database
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=postgres
DB_DATABASE=rosy_db

# JWT
JWT_SECRET=your-secret-key
JWT_EXPIRES_IN=7d

# App
PORT=3000
NODE_ENV=development
```

## 🚀 Ejecutar

```bash
# Desarrollo
npm run start:dev

# Producción
npm run build
npm run start:prod
```

## 📝 Próximos Pasos

1. Configurar TypeORM con PostgreSQL
2. Crear entidades (Business, User, Staff, Service, Appointment, etc.)
3. Implementar módulos (Auth, Users, Services, Appointments)
4. Implementar motor de disponibilidad
5. Agregar validaciones y guards
6. Configurar interceptores y filtros de errores

