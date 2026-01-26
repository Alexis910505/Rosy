# 📥 Instalar Ngrok en Windows

## 🔴 Error

```
ngrok : El término 'ngrok' no se reconoce como nombre de un cmdlet...
```

**Significado:** Ngrok no está instalado o no está en el PATH.

## ✅ Solución: Instalar Ngrok

### Opción 1: Descargar Manualmente (Recomendado)

1. **Ve a:** https://ngrok.com/download
2. **Descarga** la versión para Windows
3. **Extrae** el archivo `ngrok.exe`
4. **Coloca** `ngrok.exe` en una carpeta (ejemplo: `C:\ngrok\`)
5. **Agrega al PATH:**
   - Presiona `Win + R`
   - Escribe: `sysdm.cpl` y Enter
   - Ve a la pestaña **"Opciones avanzadas"**
   - Click en **"Variables de entorno"**
   - En "Variables del sistema", busca **"Path"**
   - Click en **"Editar"**
   - Click en **"Nuevo"**
   - Agrega: `C:\ngrok` (o la ruta donde pusiste ngrok.exe)
   - Click en **"Aceptar"** en todas las ventanas
   - **Cierra y vuelve a abrir** PowerShell

6. **Verifica:**
   ```powershell
   ngrok version
   ```

### Opción 2: Usar Chocolatey (Si lo tienes instalado)

```powershell
choco install ngrok
```

### Opción 3: Usar Scoop (Si lo tienes instalado)

```powershell
scoop install ngrok
```

### Opción 4: Usar Directamente sin PATH

Si no quieres agregar al PATH:

1. **Descarga** ngrok.exe
2. **Colócalo** en una carpeta (ejemplo: `C:\ngrok\`)
3. **Usa la ruta completa:**
   ```powershell
   C:\ngrok\ngrok.exe http 3000
   ```

## 🔐 Configurar Autenticación (Opcional pero Recomendado)

Para usar ngrok necesitas una cuenta (gratis):

1. **Crea cuenta:** https://dashboard.ngrok.com/signup
2. **Obtén tu authtoken:** https://dashboard.ngrok.com/get-started/your-authtoken
3. **Configura ngrok:**
   ```powershell
   ngrok config add-authtoken tu-token-aqui
   ```

## ✅ Verificar Instalación

```powershell
ngrok version
```

Deberías ver algo como:
```
ngrok version 3.x.x
```

## 🚀 Usar Ngrok

Después de instalar:

```powershell
# Inicia ngrok
ngrok http 3000
```

Verás algo como:
```
Forwarding: https://[url].ngrok-free.dev -> http://localhost:3000
```

## 🆘 Si Aún No Funciona

### Verificar que Está en el PATH

```powershell
$env:Path -split ';' | Select-String ngrok
```

Si no aparece, agrégalo al PATH (ver Opción 1).

### Usar Ruta Completa

```powershell
# Reemplaza con tu ruta
C:\ngrok\ngrok.exe http 3000
```

### Reiniciar PowerShell

Después de agregar al PATH, **cierra y vuelve a abrir** PowerShell.

## 📚 Más Información

- [Ngrok Download](https://ngrok.com/download)
- [Ngrok Documentation](https://ngrok.com/docs)
- [CONFIGURACION_NGROK.md](./CONFIGURACION_NGROK.md) - Guía completa de ngrok
