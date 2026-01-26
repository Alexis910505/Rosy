# 🚀 Usar Ngrok desde C:\Sdk

## 📍 Ubicación

Ngrok está en: `C:\Sdk\ngrok.exe`

## ✅ Opción 1: Usar Ruta Completa (Rápido)

Simplemente usa la ruta completa cada vez:

```powershell
# Iniciar ngrok
C:\Sdk\ngrok.exe http 3000
```

## ✅ Opción 2: Agregar al PATH (Recomendado)

Para poder usar solo `ngrok` sin la ruta completa:

1. **Presiona `Win + R`**
2. **Escribe:** `sysdm.cpl` y Enter
3. **Ve a la pestaña "Opciones avanzadas"**
4. **Click en "Variables de entorno"**
5. **En "Variables del sistema", busca "Path"**
6. **Click en "Editar"**
7. **Click en "Nuevo"**
8. **Agrega:** `C:\Sdk`
9. **Click en "Aceptar"** en todas las ventanas
10. **Cierra y vuelve a abrir PowerShell**

Después de esto, podrás usar:
```powershell
ngrok http 3000
```

## 🚀 Iniciar Ngrok

### Paso 1: Verificar que Funciona

```powershell
C:\Sdk\ngrok.exe version
```

Deberías ver la versión de ngrok.

### Paso 2: Iniciar el Backend (si no está corriendo)

```powershell
cd C:\Proyectos\rosy\backend
npm run start:dev
```

Espera a ver: `🚀 Server running on http://localhost:3000/v1`

### Paso 3: Iniciar Ngrok

En otra terminal:

```powershell
C:\Sdk\ngrok.exe http 3000
```

O si agregaste al PATH:
```powershell
ngrok http 3000
```

Verás algo como:
```
Forwarding: https://[url].ngrok-free.dev -> http://localhost:3000
```

### Paso 4: Copiar la URL

Copia la URL que muestra ngrok (la que empieza con `https://`)

### Paso 5: Actualizar Vercel

1. Ve a Vercel > Settings > Environment Variables
2. Busca `NEXT_PUBLIC_API_URL`
3. Actualiza con la nueva URL + `/v1`:
   ```
   https://[url].ngrok-free.dev/v1
   ```
4. Guarda y redeploy

## 🔍 Verificar

Abre en el navegador:
```
https://[tu-url-ngrok].ngrok-free.dev/v1
```

Deberías ver:
```
"BeautyStyle API - Sistema de Reservas para Agencias de Belleza"
```

## 💡 Crear un Alias (Opcional)

Para hacerlo más fácil, puedes crear un alias en PowerShell:

```powershell
# Agregar al perfil de PowerShell
notepad $PROFILE
```

Agrega esta línea:
```powershell
Set-Alias ngrok C:\Sdk\ngrok.exe
```

Guarda y reinicia PowerShell. Después podrás usar:
```powershell
ngrok http 3000
```

## ✅ Resumen

**Para usar ngrok ahora mismo:**
```powershell
C:\Sdk\ngrok.exe http 3000
```

**Para agregar al PATH (recomendado):**
- Agrega `C:\Sdk` al PATH del sistema
- Reinicia PowerShell
- Usa: `ngrok http 3000`
