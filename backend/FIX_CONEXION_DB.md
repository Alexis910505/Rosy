# 🔧 Solución al Error de Conexión a Base de Datos

## ❌ Error Actual

```
Error running command mssql.addObjectExplorer: command 'mssql.addObjectExplorer' not found
```

**Causa**: Estás intentando usar la extensión de **SQL Server (Microsoft SQL)** pero tu proyecto usa **PostgreSQL**.

## ✅ Solución

### Paso 1: Desinstalar extensión incorrecta (si la tienes)

1. Abre VS Code
2. Ve a Extensiones (Ctrl+Shift+X)
3. Busca "SQL Server" o "mssql"
4. Si encuentras extensiones como:
   - **SQL Server (mssql)** por Microsoft
   - Cualquier extensión que diga "mssql"
5. **Desinstálala** (click derecho → Uninstall)

### Paso 2: Instalar extensiones correctas para PostgreSQL

Instala estas extensiones:

1. **SQLTools** 
   - Autor: Alan Garcia
   - ID: `mtxr.sqltools`

2. **SQLTools PostgreSQL/Cockroach Driver**
   - Autor: Matheus Teixeira
   - ID: `mtxr.sqltools-driver-pg`

#### Cómo instalar:

1. Abre Extensiones (Ctrl+Shift+X)
2. Busca "SQLTools"
3. Instala "SQLTools" por Alan Garcia
4. Busca "SQLTools PostgreSQL"
5. Instala "SQLTools PostgreSQL/Cockroach Driver" por Matheus Teixeira
6. **Reinicia VS Code** (Importante)

### Paso 3: Configurar la conexión

1. Presiona `Ctrl+Shift+P` (Command Palette)
2. Escribe: `SQLTools: Add New Connection`
3. **IMPORTANTE**: Verás una lista de tipos de base de datos. Debes seleccionar:
   - ✅ **PostgreSQL** (busca en la lista)
   - ❌ **NO** selecciones: Databricks, MySQL, SQL Server, etc.

4. **Campos que deberías ver** (después de seleccionar PostgreSQL):

```
Connection name*: Rosy DB
Server address*: localhost
Server port*: 5432
Database*: rosy_db
Username*: postgres
Password*: postgres
```

**⚠️ SI VES CAMPOS DIFERENTES** (como "Hostname and Token", "HTTP path", "Catalog"):
- **CANCELA** el formulario (Escape o Cancelar)
- Vuelve a ejecutar `SQLTools: Add New Connection`
- Asegúrate de seleccionar **PostgreSQL**, no Databricks ni otros

5. Presiona Enter o clic en "Save Connection"

### Paso 4: Conectar

1. Ve a la barra lateral izquierda
2. Busca el ícono de **base de datos** (SQLTools)
3. Expande "Connections"
4. Haz clic derecho en "Rosy DB"
5. Selecciona "Connect"

---

## 🔍 Diferencias Importantes

| Sistema | Extensión | Driver |
|---------|-----------|--------|
| **PostgreSQL** ✅ | SQLTools | SQLTools PostgreSQL Driver |
| **SQL Server** ❌ | mssql (Microsoft) | No compatible con PostgreSQL |

**Tu proyecto usa PostgreSQL, NO SQL Server.**

---

## 📝 Verificar que funciona

Después de conectar, deberías ver:

- Un panel de SQLTools en la barra lateral
- Tu base de datos `rosy_db`
- Tablas como: `users`, `businesses`, `appointments`, etc.

Puedes hacer click derecho en cualquier tabla para:
- Ver datos
- Ejecutar queries
- Ver estructura

---

## 🐛 Si aún no funciona

1. **Reinicia VS Code completamente**
2. Verifica que PostgreSQL esté corriendo:
   ```powershell
   pg_isready
   ```
3. Verifica que puedas conectarte desde terminal:
   ```powershell
   psql -U postgres -d rosy_db
   ```
4. Si todo falla, verifica el archivo `.env` en `backend/` tiene los datos correctos
