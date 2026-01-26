# 🔒 Guía de Seguridad

Este documento describe las mejores prácticas de seguridad para el proyecto Rosy.

## ⚠️ Información Sensible

### ❌ NUNCA subir al repositorio:

- Archivos `.env` con valores reales
- Tokens de API (Vercel, Railway, Render, etc.)
- Credenciales de base de datos de producción
- Claves privadas (`.pem`, `.key`, etc.)
- URLs de ngrok con tokens
- Secrets de GitHub Actions
- Certificados SSL

### ✅ Archivos permitidos:

- `.env.example` (con valores de ejemplo)
- `docker-compose.yml` (solo con valores de desarrollo)
- Documentación con ejemplos (sin valores reales)

## 🔐 Variables de Entorno

### Backend

Crea un archivo `backend/.env` basado en `backend/.env.example`:

```env
# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=postgres  # ⚠️ Cambiar en producción
DB_DATABASE=beautystyle_db

# JWT Configuration
JWT_SECRET=your-secret-key-change-in-production  # ⚠️ Cambiar en producción
JWT_EXPIRES_IN=7d

# Application Configuration
PORT=3000
NODE_ENV=development

# CORS Configuration
# URLs permitidas separadas por comas
ALLOWED_ORIGINS=http://localhost:3000,https://your-app.vercel.app
```

### Backoffice

Crea un archivo `backoffice/.env.local`:

```env
# API Configuration
NEXT_PUBLIC_API_URL=http://localhost:3000/v1
```

## 🛡️ Mejores Prácticas

### 1. Gestión de Secrets

- **GitHub Secrets**: Usar GitHub Secrets para variables de entorno en CI/CD
- **Vercel**: Configurar variables de entorno en el dashboard de Vercel
- **Local**: Usar archivos `.env` que NO se suben al repositorio

### 2. Base de Datos

- **Desarrollo**: Usar credenciales simples (postgres/postgres) solo en local
- **Producción**: Usar credenciales fuertes y únicas
- **Docker Compose**: Solo para desarrollo local

### 3. URLs de ngrok

- **NO hardcodear** URLs de ngrok en el código
- Usar la variable de entorno `ALLOWED_ORIGINS` en el backend
- Las URLs de ngrok cambian cada vez que se reinicia

### 4. Tokens JWT

- Usar un `JWT_SECRET` fuerte y único en producción
- Generar con: `openssl rand -base64 32`
- Nunca compartir el secret en el código

### 5. CORS

- Configurar `ALLOWED_ORIGINS` con las URLs permitidas
- En desarrollo, se permiten todos los orígenes
- En producción, solo URLs específicas

## 📋 Checklist de Seguridad

Antes de hacer commit:

- [ ] No hay archivos `.env` en el commit
- [ ] No hay tokens hardcodeados en el código
- [ ] No hay URLs de ngrok hardcodeadas
- [ ] No hay credenciales de producción en el código
- [ ] Los archivos `.env.example` están actualizados
- [ ] El `.gitignore` está configurado correctamente

## 🔍 Verificar Información Sensible

Para buscar información sensible en el código:

```bash
# Buscar posibles tokens
grep -r "token.*=" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx"

# Buscar passwords hardcodeados
grep -r "password.*=" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx"

# Buscar URLs de ngrok
grep -r "ngrok" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx"
```

## 🚨 Si se expone información sensible

1. **Rotar inmediatamente** todas las credenciales expuestas
2. **Eliminar** el commit del historial (si es posible)
3. **Revisar** los logs de acceso
4. **Notificar** al equipo

## 📚 Recursos

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [GitHub Security Best Practices](https://docs.github.com/en/code-security)
- [Vercel Environment Variables](https://vercel.com/docs/concepts/projects/environment-variables)
