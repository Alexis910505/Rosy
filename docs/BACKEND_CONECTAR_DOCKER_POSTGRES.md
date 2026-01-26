# 🔗 Conectar Backend a PostgreSQL en Docker

## ✅ Verificación

Tu base de datos está en Docker (`rosy-postgres`) y tiene datos:
- ✅ 10 usuarios
- ✅ 3 businesses
- ✅ 26 services
- ✅ 6 appointments

## 🔍 Verificar Conexión

### 1. Verificar que Docker Está Exponiendo el Puerto

```powershell
docker port rosy-postgres
```

Deberías ver algo como:
```
5432/tcp -> 0.0.0.0:5432
```

Esto significa que el puerto 5432 de Docker está mapeado al puerto 5432 de tu máquina.

### 2. Verificar que el Backend Puede Conectarse

Tu `.env` tiene:
```env
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=postgres
DB_DATABASE=rosy_db
```

Esto debería funcionar si Docker está exponiendo el puerto 5432.

### 3. Probar Conexión Manualmente

```powershell
# Desde tu máquina (no desde Docker)
psql -h localhost -p 5432 -U postgres -d rosy_db
```

O si no tienes psql instalado localmente:
```powershell
docker exec -it rosy-postgres psql -U postgres -d rosy_db
```

## 🔧 Soluciones

### Solución 1: Verificar que Docker Está Corriendo

```powershell
docker ps
```

Deberías ver `rosy-postgres` en la lista.

Si no está corriendo:
```powershell
cd C:\Proyectos\rosy\backend
docker-compose up -d
```

### Solución 2: Verificar el Puerto

Si el puerto no está expuesto, verifica `docker-compose.yml`:

```yaml
ports:
  - "5432:5432"  # Debe estar así
```

### Solución 3: Verificar Logs del Backend

Cuando inicias el backend, deberías ver en los logs:

**Si se conecta correctamente:**
- No debería haber errores de conexión
- Debería poder leer datos

**Si hay error:**
- "Cannot connect to database"
- "Connection refused"
- "password authentication failed"

### Solución 4: Reiniciar el Backend

Después de verificar que Docker está corriendo:

1. **Detén el backend** (Ctrl+C)
2. **Reinicia:**
   ```powershell
   cd C:\Proyectos\rosy\backend
   npm run start:dev
   ```

3. **Revisa los logs** para ver si se conecta

## 📋 Checklist

- [ ] Docker está corriendo (`docker ps`)
- [ ] Contenedor `rosy-postgres` está activo
- [ ] Puerto 5432 está expuesto (`docker port rosy-postgres`)
- [ ] `.env` tiene la configuración correcta
- [ ] Backend se conecta sin errores (revisar logs)
- [ ] Puedes hacer login y ver datos

## 🆘 Si Aún No Funciona

### Verificar Logs del Backend

Cuando inicias el backend, busca estos mensajes:

**Éxito:**
```
[Nest] Connected to database
```

**Error:**
```
Error: connect ECONNREFUSED 127.0.0.1:5432
```

### Verificar que Puedes Conectarte desde tu Máquina

```powershell
# Probar conexión
Test-NetConnection -ComputerName localhost -Port 5432
```

Si falla, Docker no está exponiendo el puerto correctamente.

### Verificar Credenciales

Asegúrate de que las credenciales en `.env` coincidan con Docker:

```env
DB_USERNAME=postgres
DB_PASSWORD=postgres  # Debe coincidir con POSTGRES_PASSWORD en docker-compose.yml
```

## ✅ Resumen

**Tu configuración:**
- ✅ Base de datos en Docker: `rosy-postgres`
- ✅ Datos presentes (10 usuarios, 3 businesses, etc.)
- ✅ `.env` configurado para `localhost:5432`

**Verifica:**
1. Docker está corriendo
2. Puerto 5432 está expuesto
3. Backend se conecta (revisar logs)
4. Puedes hacer login

## 🎯 Próximos Pasos

1. **Verifica que Docker está corriendo:**
   ```powershell
   docker ps
   ```

2. **Verifica el puerto:**
   ```powershell
   docker port rosy-postgres
   ```

3. **Reinicia el backend** y revisa los logs

4. **Intenta hacer login** desde el frontend

¿Qué ves en los logs del backend cuando lo inicias? ¿Hay algún error de conexión?
