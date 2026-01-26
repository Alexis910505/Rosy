# Configuración de Variables de Entorno

## Crear archivo .env.local

Crea un archivo `backoffice/.env.local` con:

```env
# API Configuration
NEXT_PUBLIC_API_URL=http://localhost:3000/v1
```

## Variables Requeridas

### API
- `NEXT_PUBLIC_API_URL`: URL del backend API
  - Desarrollo: `http://localhost:3000/v1`
  - Producción: URL de tu backend desplegado (ej: `https://api.yourapp.com/v1`)

## Configuración en Vercel

Para producción en Vercel:

1. Ve a tu proyecto en Vercel
2. Settings → Environment Variables
3. Agrega:
   - `NEXT_PUBLIC_API_URL` = `https://your-backend-url.com/v1`

## Notas Importantes

⚠️ **NUNCA** subas el archivo `.env.local` al repositorio. Está en `.gitignore` por seguridad.

Las variables que empiezan con `NEXT_PUBLIC_` son expuestas al cliente, así que no incluyas información sensible.
