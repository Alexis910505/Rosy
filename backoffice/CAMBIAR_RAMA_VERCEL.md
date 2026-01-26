# 🔄 Cambiar Rama en Vercel - Guía Paso a Paso

## 🎯 Objetivo

Cambiar la rama de producción en Vercel de `master` a `main`.

## 📋 Pasos Detallados

### Paso 1: Acceder a tu Proyecto en Vercel

1. Abre tu navegador
2. Ve a: **https://vercel.com/dashboard**
3. Inicia sesión si es necesario
4. Busca tu proyecto **`beautystyle-backoffice`** (o el nombre que le hayas dado)
5. **Click en el nombre del proyecto** para abrirlo

### Paso 2: Ir a Settings

1. En la parte superior de la página del proyecto, verás varias pestañas:
   - Overview
   - Deployments
   - **Settings** ← Click aquí
   - Analytics
   - etc.

2. **Click en "Settings"** (⚙️ icono o texto)

### Paso 3: Buscar la Sección Git

1. En el menú lateral izquierdo de Settings, verás varias opciones:
   - General
   - **Git** ← Click aquí
   - Environment Variables
   - Domains
   - etc.

2. **Click en "Git"** en el menú lateral

### Paso 4: Cambiar Production Branch

1. En la sección **"Production Branch"**, verás:
   - Un campo que probablemente dice: `master`
   - O un dropdown con la rama actual

2. **Click en el campo o dropdown** de "Production Branch"

3. Selecciona **`main`** de la lista

4. **Los cambios se guardan automáticamente** (o busca un botón "Save")

### Paso 5: Verificar Preview Branches (Opcional)

1. En la misma sección, verás **"Preview Branches"**
2. Puedes dejar `main` o agregar otras ramas si quieres
3. Esto es opcional

### Paso 6: Redeploy (Recomendado)

Para aplicar los cambios inmediatamente:

1. Ve a la pestaña **"Deployments"** (arriba)
2. Busca el último deployment
3. Click en los **3 puntos** (⋯) a la derecha del deployment
4. Selecciona **"Redeploy"**
5. **Desactiva** "Use existing Build Cache" (opcional, pero recomendado)
6. Click en **"Redeploy"**

## 🎯 Ubicación Visual

```
Vercel Dashboard
└── Tu Proyecto (beautystyle-backoffice)
    └── Settings (⚙️)
        └── Git (en menú lateral)
            └── Production Branch: [master] → Cambiar a [main]
```

## ✅ Verificar que Funcionó

Después de cambiar y hacer redeploy, en los logs del próximo deployment deberías ver:

```
Cloning github.com/Alexis910505/beautystyle (Branch: main, Commit: ...)
```

En lugar de:

```
Cloning github.com/Alexis910505/beautystyle (Branch: master, Commit: ...)
```

## 🔍 Si No Encuentras la Opción

### Alternativa 1: General Settings

1. Ve a **Settings** > **General**
2. Busca **"Production Branch"** o **"Git Branch"**
3. Cambia de `master` a `main`

### Alternativa 2: Desde Deployments

1. Ve a **Deployments**
2. Click en un deployment
3. Busca **"Settings"** o **"Configure"**
4. Busca la opción de rama

### Alternativa 3: Re-conectar el Repositorio

Si no encuentras la opción:

1. Ve a **Settings** > **Git**
2. Busca **"Disconnect"** o **"Reconnect"**
3. Re-conecta el repositorio
4. Durante la reconexión, selecciona la rama `main`

## ⚠️ Notas Importantes

- **Los cambios se guardan automáticamente** en Vercel
- **No necesitas hacer commit** de nada, es solo configuración en Vercel
- **El próximo deployment** usará la rama `main` automáticamente
- **Los deployments anteriores** seguirán existiendo, pero los nuevos usarán `main`

## 🆘 Si Tienes Problemas

1. **Refresca la página** (F5)
2. **Cierra sesión y vuelve a entrar** en Vercel
3. **Verifica que tengas permisos** de administrador en el proyecto
4. **Contacta a Vercel Support** si nada funciona

## 📚 Más Información

- [VERCEL_RAMA_MASTER.md](../docs/VERCEL_RAMA_MASTER.md) - Más detalles sobre este problema
- [GUIA_VERCEL_PASO_A_PASO.md](./GUIA_VERCEL_PASO_A_PASO.md) - Guía completa de Vercel
