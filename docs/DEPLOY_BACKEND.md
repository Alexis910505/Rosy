# 🚀 Desplegar Backend en Internet

Guía para desplegar el backend NestJS en producción con base de datos PostgreSQL.

## 🎯 Opciones de Deploy

### Opción 1: Railway (Recomendado) ⭐

**Railway** es excelente para aplicaciones con base de datos PostgreSQL.

#### Ventajas:
- ✅ PostgreSQL incluido
- ✅ Deploy automático desde GitHub
- ✅ SSL/HTTPS automático
- ✅ Variables de entorno fáciles
- ✅ Logs en tiempo real
- ✅ Plan gratuito generoso

#### Pasos:

1. **Crear cuenta:**
   - Ve a https://railway.app
   - Inicia sesión con GitHub

2. **Crear nuevo proyecto:**
   - Click en "New Project"
   - Selecciona "Deploy from GitHub repo"
   - Selecciona el repositorio `beautystyle-backend`

3. **Agregar base de datos PostgreSQL:**
   - Click en "New" > "Database" > "PostgreSQL"
   - Railway creará automáticamente la base de datos

4. **Configurar variables de entorno:**
   - Ve a "Variables" en el servicio del backend
   - Agrega:
     ```
     NODE_ENV=production
     PORT=3000
     DB_HOST=${{Postgres.PGHOST}}
     DB_PORT=${{Postgres.PGPORT}}
     DB_USERNAME=${{Postgres.PGUSER}}
     DB_PASSWORD=${{Postgres.PGPASSWORD}}
     DB_DATABASE=${{Postgres.PGDATABASE}}
     JWT_SECRET=tu-secret-key-super-segura-aqui
     JWT_EXPIRES_IN=7d
     ALLOWED_ORIGINS=https://tu-backoffice.vercel.app,https://tu-dominio.com
     ```
   - Railway usa `${{Postgres.VARIABLE}}` para referenciar la base de datos

5. **Ejecutar migraciones:**
   - En "Settings" > "Deploy" > "Deploy Command"
   - Agrega: `npm run build && npm run migration:run && npm run start:prod`
   - O ejecuta manualmente después del primer deploy

6. **Deploy:**
   - Railway desplegará automáticamente
   - Obtendrás una URL como: `https://beautystyle-backend-production.up.railway.app`

### Opción 2: Render

**Render** es similar a Railway, también muy fácil de usar.

#### Pasos:

1. **Crear cuenta:** https://render.com
2. **Nuevo Web Service:**
   - Conecta tu repositorio de GitHub
   - Selecciona `beautystyle-backend`
   - Configura:
     - **Build Command:** `npm install && npm run build`
     - **Start Command:** `npm run start:prod`
     - **Environment:** Node

3. **Agregar PostgreSQL:**
   - Click en "New" > "PostgreSQL"
   - Render creará la base de datos

4. **Variables de entorno:**
   ```
   NODE_ENV=production
   PORT=3000
   DB_HOST=<de-render-postgres>
   DB_PORT=5432
   DB_USERNAME=<usuario>
   DB_PASSWORD=<password>
   DB_DATABASE=<nombre-db>
   JWT_SECRET=tu-secret-key
   JWT_EXPIRES_IN=7d
   ALLOWED_ORIGINS=https://tu-backoffice.vercel.app
   ```

5. **Deploy:**
   - Render desplegará automáticamente
   - URL: `https://beautystyle-backend.onrender.com`

### Opción 3: Docker + VPS

Para más control, puedes usar Docker en un VPS (DigitalOcean, AWS, etc.).

#### Pasos:

1. **Construir imagen:**
   ```bash
   cd backend
   docker build -t beautystyle-backend .
   ```

2. **Ejecutar contenedor:**
   ```bash
   docker run -d \
     -p 3000:3000 \
     -e DB_HOST=tu-postgres-host \
     -e DB_PORT=5432 \
     -e DB_USERNAME=postgres \
     -e DB_PASSWORD=tu-password \
     -e DB_DATABASE=rosy_db \
     -e JWT_SECRET=tu-secret \
     -e ALLOWED_ORIGINS=https://tu-frontend.com \
     --name beautystyle-backend \
     beautystyle-backend
   ```

3. **Con Nginx como reverse proxy:**
   ```nginx
   server {
       listen 80;
       server_name api.tu-dominio.com;

       location / {
           proxy_pass http://localhost:3000;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection 'upgrade';
           proxy_set_header Host $host;
           proxy_cache_bypass $http_upgrade;
       }
   }
   ```

## 🔧 Configuración de Base de Datos

### Ejecutar Migraciones

Después del primer deploy, necesitas ejecutar las migraciones:

```bash
# Opción 1: Desde Railway CLI
railway run npm run migration:run

# Opción 2: Desde Render Shell
# Ve a Shell en Render y ejecuta:
npm run migration:run

# Opción 3: Manualmente
# Conecta a la base de datos y ejecuta los archivos SQL en backend/migrations/
```

### Crear Super Admin

```bash
# Desde Railway CLI
railway run npm run create-super-admin

# O desde Render Shell
npm run create-super-admin
```

## 🔐 Variables de Entorno Requeridas

```env
# Aplicación
NODE_ENV=production
PORT=3000

# Base de Datos
DB_HOST=tu-postgres-host
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=tu-password-segura
DB_DATABASE=rosy_db

# JWT
JWT_SECRET=tu-secret-key-super-segura-minimo-32-caracteres
JWT_EXPIRES_IN=7d

# CORS
ALLOWED_ORIGINS=https://tu-backoffice.vercel.app,https://tu-dominio.com
```

## 📋 Checklist de Deploy

- [ ] Base de datos PostgreSQL creada
- [ ] Variables de entorno configuradas
- [ ] Migraciones ejecutadas
- [ ] Super admin creado
- [ ] CORS configurado con URLs del frontend
- [ ] JWT_SECRET seguro generado
- [ ] Backend accesible desde internet
- [ ] Pruebas de endpoints funcionando
- [ ] Logs verificados

## 🧪 Verificar Deploy

### Probar endpoints:

```bash
# Health check
curl https://tu-backend.com/v1

# Login
curl -X POST https://tu-backend.com/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password"}'
```

### Ver logs:

- **Railway:** Dashboard > Logs
- **Render:** Dashboard > Logs
- **Docker:** `docker logs beautystyle-backend`

## 🔄 Deploy Automático con GitHub Actions

Ya está configurado el workflow `.github/workflows/deploy-backend.yml`.

Para usarlo:

1. **Railway:**
   - Obtén tu token: Railway Dashboard > Account > Tokens
   - Agrega secret en GitHub: `RAILWAY_TOKEN`
   - Agrega secret: `RAILWAY_SERVICE_ID`

2. **Render:**
   - Obtén API key: Render Dashboard > Account > API Keys
   - Agrega secret: `RENDER_API_KEY`
   - Agrega secret: `RENDER_SERVICE_ID`

3. **Push a main:**
   ```bash
   git push origin main
   ```
   - El workflow desplegará automáticamente

## 🐛 Solución de Problemas

### Error: "Cannot connect to database"

**Problema:** La base de datos no es accesible.

**Solución:**
- Verifica que las variables de entorno estén correctas
- Verifica que la base de datos esté corriendo
- Verifica firewall/security groups

### Error: "Migration failed"

**Problema:** Las migraciones fallan.

**Solución:**
- Ejecuta migraciones manualmente
- Verifica que la base de datos esté vacía o en el estado correcto
- Revisa los logs de migración

### Error: "CORS policy"

**Problema:** El frontend no puede hacer requests.

**Solución:**
- Agrega la URL del frontend a `ALLOWED_ORIGINS`
- Verifica que CORS esté habilitado en `main.ts`

### Error: "JWT_SECRET not defined"

**Problema:** Falta la variable de entorno.

**Solución:**
- Agrega `JWT_SECRET` en las variables de entorno
- Usa un secret seguro (mínimo 32 caracteres)

## 📚 Recursos

- [Railway Documentation](https://docs.railway.app)
- [Render Documentation](https://render.com/docs)
- [NestJS Deployment](https://docs.nestjs.com/recipes/deployment)
- [PostgreSQL on Railway](https://docs.railway.app/databases/postgresql)

## 🎯 Recomendación

Para producción, **recomiendo Railway** porque:
- PostgreSQL incluido sin configuración adicional
- Deploy automático desde GitHub
- SSL/HTTPS automático
- Plan gratuito generoso
- Muy fácil de usar

## 🔗 URLs de Ejemplo

Después del deploy:

- **Railway:** `https://beautystyle-backend-production.up.railway.app`
- **Render:** `https://beautystyle-backend.onrender.com`
- **Custom:** `https://api.beautystyle.com`
