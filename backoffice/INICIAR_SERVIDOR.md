# 🚀 Iniciar Servidor del Backoffice

## ✅ Configuración Lista

El backoffice está configurado para conectarse al backend en:
```
https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

## 📋 Iniciar el Servidor

### Opción 1: Desde la Terminal

```bash
cd backoffice
npm run dev
```

El servidor se iniciará en: **http://localhost:3000**

### Opción 2: Desde VS Code

1. Abre la terminal integrada (Ctrl + `)
2. Navega a la carpeta backoffice:
   ```bash
   cd backoffice
   ```
3. Ejecuta:
   ```bash
   npm run dev
   ```

## 🧪 Verificar que Funciona

### 1. Abre el Navegador

Ve a: **http://localhost:3000**

### 2. Abre la Consola del Navegador

Presiona **F12** o **Ctrl + Shift + I**

### 3. Verifica la Conexión

En la consola, ejecuta:
```javascript
fetch('https://bilateral-nosebanded-erma.ngrok-free.dev/v1')
  .then(r => r.json())
  .then(console.log)
  .catch(console.error)
```

Si ves una respuesta, la conexión funciona ✅

### 4. Prueba el Login

1. Intenta hacer login con credenciales válidas
2. Revisa la pestaña "Network" en las DevTools
3. Verifica que las peticiones lleguen al backend

## 🔍 Verificar Variables de Entorno

El archivo `.env.local` debe contener:
```env
NEXT_PUBLIC_API_URL=https://bilateral-nosebanded-erma.ngrok-free.dev/v1
```

Para verificar:
```bash
cd backoffice
cat .env.local
# O en Windows PowerShell:
Get-Content .env.local
```

## ⚠️ Problemas Comunes

### El servidor no inicia

**Solución:**
```bash
cd backoffice
npm install
npm run dev
```

### Error de conexión al backend

**Verifica:**
1. Que el backend esté corriendo
2. Que ngrok esté activo
3. Que la URL en `.env.local` sea correcta
4. Que CORS esté configurado en el backend

### Puerto 3000 ocupado

**Solución:**
Next.js automáticamente usará el puerto 3001, 3002, etc.

O especifica un puerto:
```bash
PORT=3001 npm run dev
```

## 📚 Más Información

- [README_DEPLOY.md](./README_DEPLOY.md) - Configuración de deploy
- [../docs/CONFIGURACION_COMPLETA.md](../docs/CONFIGURACION_COMPLETA.md) - Configuración completa
- [../docs/CONFIGURACION_NGROK.md](../docs/CONFIGURACION_NGROK.md) - Guía de ngrok
