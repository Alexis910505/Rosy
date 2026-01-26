# Rosy Backoffice - Panel de Administración

Panel web de administración para el sistema de reservas Rosy, construido con Next.js 14 y React.

## 📥 Clonar Solo Esta Carpeta

Si solo trabajas en el backoffice, puedes clonar únicamente esta carpeta:

```bash
# Crear un directorio vacío
mkdir rosy-backoffice
cd rosy-backoffice

# Inicializar git
git init

# Agregar el remote
git remote add origin https://github.com/Alexis910505/beautystyle.git

# Habilitar sparse checkout
git config core.sparseCheckout true

# Especificar qué carpetas incluir
echo "backoffice/*" >> .git/info/sparse-checkout
echo "docs/*" >> .git/info/sparse-checkout
echo ".gitignore" >> .git/info/sparse-checkout
echo "README.md" >> .git/info/sparse-checkout

# Clonar solo lo especificado
git pull origin master
```

O simplemente clona el repositorio completo y trabaja solo en la carpeta `backoffice/`.

## 🚀 Inicio Rápido

### Instalación

```bash
cd backoffice
npm install
```

### Configuración

Crear archivo `.env.local`:

```env
NEXT_PUBLIC_API_URL=http://localhost:3000/v1
```

### Ejecutar

```bash
# Desarrollo
npm run dev

# Producción
npm run build
npm start
```

La aplicación estará disponible en `http://localhost:3000`

## 📁 Estructura

```
backoffice/
├── src/
│   ├── app/              # Páginas Next.js (App Router)
│   │   ├── login/        # Página de login
│   │   └── dashboard/    # Panel de administración
│   │       ├── services/  # CRUD de servicios
│   │       ├── staff/    # CRUD de empleados
│   │       ├── appointments/ # Vista de agenda
│   │       ├── working-hours/ # Gestión de horarios
│   │       └── time-offs/    # Gestión de bloqueos
│   ├── components/        # Componentes reutilizables
│   │   └── layout/       # Sidebar, Header
│   ├── lib/              # Utilidades
│   │   └── api.ts        # Cliente API
│   └── store/            # Estado global (Zustand)
│       └── authStore.ts  # Store de autenticación
└── package.json
```

## 🎨 Características

- ✅ Login de empleados/admin
- ✅ Dashboard con estadísticas
- ✅ CRUD completo de servicios
- ✅ CRUD completo de empleados
- ✅ Vista de agenda/calendario
- ✅ Gestión de horarios de trabajo
- ✅ Gestión de bloqueos (time-offs)
- ✅ Cambio de estado de citas

## 🛠️ Tecnologías

- **Next.js 14** - Framework React
- **TypeScript** - Tipado estático
- **Tailwind CSS** - Estilos
- **Axios** - Cliente HTTP
- **Zustand** - Gestión de estado
- **React Hook Form** - Formularios
- **date-fns** - Manejo de fechas

## 📝 Próximos Pasos

1. Configurar `.env.local` con la URL de la API
2. Ejecutar `npm install`
3. Ejecutar `npm run dev`
4. Iniciar sesión con credenciales de empleado

## 🔐 Autenticación

El backoffice usa el endpoint `/auth/staff/login` para autenticarse. El token se guarda en cookies y se incluye automáticamente en todas las peticiones.

