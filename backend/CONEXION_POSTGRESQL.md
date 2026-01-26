# 🔌 Guía Rápida: Conectar PostgreSQL en VS Code

## ❌ Error Común

Si ves un formulario con estos campos:
- ❌ "Hostname and Token"
- ❌ "HTTP path"
- ❌ "Catalog"
- ❌ "Schema"

**ESTO ES PARA DATABRICKS, NO PARA POSTGRESQL**

## ✅ Solución: Campos Correctos para PostgreSQL

Cuando seleccionas **PostgreSQL** en SQLTools, deberías ver:

```
Connection name*: Rosy DB
Server address*: localhost  
Server port*: 5432
Database*: rosy_db
Username*: postgres
Password*: postgres
```

## 📝 Pasos Exactos

### 1. Abre Command Palette
- Presiona `Ctrl+Shift+P`

### 2. Busca el comando
- Escribe: `SQLTools: Add New Connection`
- Presiona Enter

### 3. Selecciona PostgreSQL
Verás una lista desplegable con opciones como:
- PostgreSQL ✅ (SELECCIONA ESTE)
- MySQL
- SQL Server  
- Databricks
- Oracle
- etc.

**⚠️ NO selecciones Databricks, MySQL u otros**

### 4. Completa los campos

Usa estos valores exactos:

| Campo | Valor |
|-------|-------|
| Connection name* | `Rosy DB` |
| Server address* | `localhost` |
| Server port* | `5432` |
| Database* | `rosy_db` |
| Username* | `postgres` |
| Password* | `postgres` |

### 5. Guarda

- Presiona Enter o haz clic en "Save Connection"

### 6. Conecta

1. Ve a la barra lateral izquierda
2. Busca el ícono de **base de datos** (SQLTools)
3. Expande "Connections"
4. Haz clic derecho en "Rosy DB"
5. Selecciona "Connect"

---

## 🐛 Si Sigues Viendo Databricks

1. **Cancela** el formulario actual (Escape)
2. Ve a Extensiones (Ctrl+Shift+X)
3. Verifica que tengas instalado:
   - ✅ SQLTools
   - ✅ SQLTools PostgreSQL/Cockroach Driver
4. **Reinicia VS Code completamente**
5. Intenta de nuevo desde el paso 1

---

## ✅ Verificación

Después de conectar exitosamente, deberías ver:

- Panel de SQLTools en la barra lateral
- Base de datos `rosy_db` expandida
- Tablas como: `users`, `businesses`, `appointments`, etc.

Si haces clic derecho en una tabla, podrás:
- Ver datos
- Ejecutar queries
- Ver estructura

---

## 📊 Tu Configuración de Base de Datos

Según tu proyecto, estos son los valores correctos:

```env
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=postgres
DB_DATABASE=rosy_db
```
