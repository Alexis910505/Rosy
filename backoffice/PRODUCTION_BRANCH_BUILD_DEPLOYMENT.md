# ✅ Encontrar Production Branch en Build and Deployment

## 🎯 Ubicación Correcta

La opción **"Production Branch"** está en **Settings > Build and Deployment**, NO en General ni Git.

## 📋 Pasos Exactos

### Paso 1: Ir a Build and Deployment

1. En el menú lateral de Settings que estás viendo
2. **Click en "Build and Deployment"** (segunda opción del menú)
3. Esto abrirá la configuración de build y deployment

### Paso 2: Buscar Production Branch

1. En la página de "Build and Deployment", **scroll hacia abajo**
2. Busca una sección que diga:
   - **"Production Branch"**
   - O **"Git Branch"**
   - O **"Deployment Branch"**
   - O **"Branch"**

3. Verás algo como:
   ```
   Production Branch
   master ▼
   ```

### Paso 3: Cambiar a `main`

1. **Click en el dropdown** que muestra `master`
2. Selecciona **`main`** de la lista
3. Los cambios se guardan automáticamente

### Paso 4: Verificar

1. Después de cambiar, ve a **Deployments**
2. El próximo deployment debería usar `main`
3. En los logs verás: `Branch: main`

## 🎯 Resumen Visual

```
Settings
  → Build and Deployment ← Click aquí
    → Scroll hacia abajo
      → Production Branch: [master] → Cambiar a [main]
```

## ✅ Después de Cambiar

- ✅ La rama de producción será `main`
- ✅ Los próximos deployments usarán `main` automáticamente
- ✅ No necesitarás hacer nada más

## 🔍 Si No Aparece

Si después de hacer scroll no encuentras "Production Branch":

1. Busca con **Ctrl+F**: "Production" o "Branch"
2. O busca en otras secciones de "Build and Deployment"
3. Puede estar en una subsección como "Git" dentro de Build and Deployment

## 📚 Más Información

- [SOLUCION_RAMA_VERCEL_SIN_OPCION.md](./SOLUCION_RAMA_VERCEL_SIN_OPCION.md) - Si no encuentras la opción
- [GUIA_VERCEL_PASO_A_PASO.md](./GUIA_VERCEL_PASO_A_PASO.md) - Guía completa
