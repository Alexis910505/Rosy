# Guía de Conexión a PostgreSQL desde VS Code

## 🔌 Datos de Conexión

```
Host: localhost
Port: 5432
Username: postgres
Password: postgres
Database: rosy_db
```

## 📦 Opción 1: SQLTools (Recomendado)

### Instalación

1. Abre VS Code
2. Ve a Extensiones (Ctrl+Shift+X)
3. Busca e instala:
   - **SQLTools** (por Alan Garcia)
   - **SQLTools PostgreSQL/Cockroach Driver** (por Matheus Teixeira)

### Configuración

1. Abre el Command Palette (Ctrl+Shift+P)
2. Escribe: `SQLTools: Add New Connection`
3. Selecciona: `PostgreSQL`
4. Completa los siguientes datos:

```
Connection Name: Rosy DB
Server: localhost
Port: 5432
Database: rosy_db
Username: postgres
Password: postgres
```

5. Presiona Enter para guardar

### Usar la conexión

1. En la barra lateral izquierda, busca el ícono de SQLTools (base de datos)
2. Expande "Connections"
3. Haz clic derecho en "Rosy DB" y selecciona "Connect"
4. Ahora podrás ver todas las tablas y bases de datos
5. Puedes ejecutar queries SQL directamente desde VS Code

---

## 📦 Opción 2: Extensión PostgreSQL

### Instalación

1. Busca en Extensiones: **PostgreSQL** (por Chris Kolkman)
2. Instala la extensión

### Configuración

1. Abre el panel "PostgreSQL" en la barra lateral
2. Haz clic en el ícono "+" para agregar conexión
3. Completa los datos:

```
Host: localhost
Port: 5432
Database: rosy_db
User: postgres
Password: postgres
```

4. Guarda la conexión

---

## 🧪 Verificar Conexión

Después de conectar, deberías poder ver:

- `rosy_db` (tu base de datos)
- Tablas como: `users`, `businesses`, `appointments`, `services`, etc.

## 🔍 Ejemplo de Query

Puedes ejecutar queries directamente desde SQLTools:

```sql
-- Ver todas las tablas
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';

-- Ver usuarios
SELECT id, email, name, role 
FROM users 
LIMIT 10;

-- Ver citas
SELECT id, date, start_time, end_time, status 
FROM appointments 
ORDER BY date DESC 
LIMIT 10;
```

---

## ⚠️ Nota Importante

Tu proyecto usa **PostgreSQL**, no MySQL. Si intentas usar una extensión de MySQL, no funcionará. Usa las extensiones mencionadas arriba que son específicas para PostgreSQL.

---

## 🐛 Troubleshooting

### Error: "connection refused"
- Verifica que PostgreSQL esté corriendo
- En Windows: Verifica en "Servicios" (services.msc) que "postgresql-x64-XX" esté ejecutándose
- O ejecuta: `pg_isready` en la terminal

### Error: "password authentication failed"
- Verifica que la contraseña sea correcta (actualmente es `postgres`)
- Puedes cambiarla si quieres, pero asegúrate de actualizar el `.env` también

### No aparece la conexión
- Reinicia VS Code después de instalar las extensiones
- Verifica que el driver de PostgreSQL esté instalado (SQLTools requiere el driver adicional)
