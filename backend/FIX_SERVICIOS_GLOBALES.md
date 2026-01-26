# 🔧 Fix: Servicios Globales No Se Muestran

## 🔴 Problema Detectado

Los servicios en la base de datos tienen `business_id = NULL` (servicios globales), pero el código estaba filtrando para mostrar solo servicios del `business_id` del usuario.

**Resultado:** Los usuarios no veían los servicios que crearon anteriormente porque tienen `business_id = NULL`.

## ✅ Solución Aplicada

Se modificó la lógica en `ServicesService` para que cuando un usuario tiene un `business_id`, muestre:
1. ✅ Servicios de su business (`business_id = su business_id`)
2. ✅ Servicios globales (`business_id = NULL`)

### Cambios Realizados

**Antes:**
```typescript
// Solo servicios del business
if (businessId) {
  queryBuilder.where('service.business_id = :businessId', { businessId });
}
```

**Después:**
```typescript
// Servicios del business Y servicios globales
if (businessId) {
  queryBuilder.where(
    '(service.business_id = :businessId OR service.business_id IS NULL)',
    { businessId }
  );
}
```

### Métodos Corregidos

1. ✅ `findActive()` - Para obtener servicios activos
2. ✅ `findAll()` - Para obtener todos los servicios
3. ✅ `findOne()` - Para obtener un servicio específico
4. ✅ `getCategories()` - Para obtener categorías

## 🔄 Desplegar a Producción

**⚠️ IMPORTANTE:** Estos cambios necesitan desplegarse a producción.

### Opción 1: Despliegue Automático (GitHub Actions)

Si tienes configurados los secrets en GitHub, el despliegue se ejecutará automáticamente cuando hagas push a `main`.

**Verificar:**
1. Ve a: https://github.com/Alexis910505/beautystyle/actions
2. Busca el workflow "Deploy Backend"
3. Verifica que se esté ejecutando o que haya completado exitosamente

### Opción 2: Despliegue Manual

**Railway:**
```bash
cd backend
railway up
```

**Render:**
1. Ve a tu dashboard de Render
2. Selecciona tu servicio de backend
3. Ve a "Manual Deploy" > "Deploy latest commit"

**Ver más detalles en:** `docs/DEPLOY_CAMBIOS_PRODUCCION.md`

## ✅ Verificar

Después de reiniciar:

1. **Haz login** con cualquier usuario
2. **Intenta obtener servicios:**
   ```
   GET https://bilateral-nosebanded-erma.ngrok-free.dev/v1/services
   Authorization: Bearer [tu-token]
   ```
3. **Deberías ver:**
   - Servicios de tu business (si los tienes)
   - Servicios globales (con `business_id = NULL`)

## 📋 Datos en la Base de Datos

Según la verificación:
- ✅ 26 servicios (todos con `business_id = NULL` - servicios globales)
- ✅ 6 appointments (con `business_id = 09126c14-e32a-4d65-a77b-55e020b1b8d4` - Rosy)

**Ahora deberías ver los 26 servicios** cuando hagas login con cualquier usuario que tenga un `business_id`.

## 🎯 Resumen

**Problema:**
- Servicios con `business_id = NULL` no se mostraban
- Solo se mostraban servicios del `business_id` del usuario

**Solución:**
- Mostrar servicios del business Y servicios globales
- Cambios aplicados en 4 métodos del `ServicesService`

**Acción requerida:**
- Reiniciar el backend para aplicar los cambios
