# 🔍 Dónde Encontrar "Production Branch" en Vercel

## 🎯 Ubicación de Production Branch

La opción **"Production Branch"** puede estar en diferentes lugares según la versión de Vercel. Aquí están todas las ubicaciones posibles:

## 📍 Opción 1: Settings > General (Más Común)

1. Ve a **Settings** (⚙️)
2. En el menú lateral, click en **"General"** (NO en "Git")
3. Scroll hacia abajo
4. Busca la sección **"Production Branch"** o **"Git Branch"**
5. Cambia de `master` a `main`

## 📍 Opción 2: Settings > Git (Scroll Abajo)

1. Ve a **Settings** > **Git** (donde estás ahora)
2. **Scroll hacia abajo** en la página
3. Busca una sección que diga **"Production Branch"** o **"Deployment Settings"**
4. Cambia de `master` a `main`

## 📍 Opción 3: Al Hacer Deploy

Si no encuentras la opción en Settings:

1. Ve a **Deployments**
2. Click en el botón **"..."** (3 puntos) de cualquier deployment
3. Busca **"Configure"** o **"Settings"**
4. Busca la opción de rama

## 📍 Opción 4: Desde el Dashboard del Proyecto

1. En la página principal del proyecto (Overview)
2. Busca un botón o enlace que diga **"Configure"** o **"Project Settings"**
3. Busca **"Production Branch"**

## 🔄 Método Alternativo: Re-conectar el Repositorio

Si no encuentras la opción, puedes re-conectar el repositorio:

1. Ve a **Settings** > **Git**
2. Busca un botón que diga **"Disconnect"** o **"Change Repository"**
3. Click en **"Disconnect"**
4. Click en **"Connect Git Repository"** o **"Add Git Repository"**
5. Selecciona tu repositorio `beautystyle`
6. **Durante la conexión**, Vercel te preguntará qué rama usar
7. Selecciona **`main`** como rama de producción

## 🎯 Búsqueda Rápida

En la página de Settings, usa **Ctrl+F** (o Cmd+F en Mac) y busca:
- "Production"
- "Branch"
- "master"
- "main"

Esto te llevará directamente a la opción.

## 📸 Qué Buscar Visualmente

Busca algo que se vea así:

```
Production Branch
master ▼
```

O:

```
Git Branch
master ▼
```

O:

```
Deployment Branch
master ▼
```

## ✅ Después de Cambiar

1. Los cambios se guardan automáticamente
2. El próximo deployment usará `main`
3. Puedes hacer un redeploy manual para verificar

## 🆘 Si Aún No Lo Encuentras

1. **Toma una captura de pantalla** de toda la página de Settings
2. **Scroll completo** y busca en todas las secciones:
   - General
   - Git
   - Environment Variables
   - Domains
   - Functions
   - etc.

3. O simplemente **re-conecta el repositorio** (método más seguro)

## 💡 Consejo

La forma más fácil es **re-conectar el repositorio**:
- Es rápido (2 minutos)
- Garantiza que todo esté configurado correctamente
- Te permite seleccionar la rama durante la conexión
