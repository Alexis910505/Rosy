# Multi-Tenant Architecture

## 🏢 Concepto

El sistema está diseñado como **SaaS Multi-tenant**, donde múltiples agencias de belleza pueden usar la misma plataforma, cada una con sus propios:
- Empleados
- Servicios
- Clientes
- Citas
- Configuraciones

## 🔐 Aislamiento de Datos

### Estrategia: Row-Level Security (RLS)

Cada tabla principal tiene un campo `business_id` que identifica a qué agencia pertenece el registro:

```sql
-- Ejemplo: Todas las citas tienen business_id
SELECT * FROM appointments WHERE business_id = 'uuid-de-la-agencia';
```

### Tablas con business_id

- ✅ `users` - Clientes de la agencia
- ✅ `staff` - Empleados de la agencia
- ✅ `services` - Servicios ofrecidos
- ✅ `appointments` - Citas reservadas
- ✅ `locations` - Sucursales (si aplica)
- ✅ `time_offs` - Bloqueos de horarios
- ✅ `businesses` - La agencia misma

### Tablas sin business_id (relacionales)

- `appointment_services` - Relación N:M (ya está aislada por appointment_id)
- `staff_services` - Relación N:M (ya está aislada por staff_id)
- `working_hours` - Relación 1:N con staff (ya está aislada por staff_id)
- `notifications` - Relación 1:N con user (ya está aislada por user_id)

## 🚪 Registro de Nueva Agencia

### Flujo de Onboarding

1. **Registro de Business**
   ```
   POST /auth/business/register
   {
     "name": "Salón de Belleza María",
     "email": "maria@salon.com",
     "phone": "+1234567890",
     "password": "secure123"
   }
   ```

2. **Login de Business**
   ```
   POST /auth/business/login
   {
     "email": "maria@salon.com",
     "password": "secure123"
   }
   ```
   Retorna JWT con `business_id` en el payload.

3. **Crear Primer Admin/Staff**
   ```
   POST /admin/staff
   {
     "name": "María",
     "email": "maria@salon.com",
     "password": "secure123",
     "role": "admin"
   }
   ```

4. **Configurar Servicios y Horarios**
   - Crear servicios
   - Crear empleados
   - Configurar horarios de trabajo

## 🔒 Seguridad Multi-Tenant

### 1. Guards en NestJS

Crear un guard que verifique que el usuario pertenezca a la agencia:

```typescript
// business.guard.ts
@Injectable()
export class BusinessGuard implements CanActivate {
  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest();
    const user = request.user; // Del JWT
    const businessId = request.params.businessId || request.body.business_id;
    
    // Verificar que el usuario pertenezca a esa agencia
    return user.business_id === businessId;
  }
}
```

### 2. Decorator para Business ID

```typescript
// business.decorator.ts
export const Business = createParamDecorator(
  (data: unknown, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest();
    return request.user.business_id; // Del JWT
  },
);
```

### 3. Uso en Controllers

```typescript
@Controller('services')
export class ServicesController {
  @Get()
  async getServices(@Business() businessId: string) {
    // Automáticamente filtra por business_id
    return this.servicesService.findAll(businessId);
  }
}
```

### 4. Repository Pattern con Filtro Automático

```typescript
// services.repository.ts
async findAll(businessId: string): Promise<Service[]> {
  return this.serviceRepository.find({
    where: { business_id: businessId, is_active: true }
  });
}
```

## 📱 Autenticación Multi-Tenant

### JWT Payload

```typescript
{
  "sub": "user-uuid",
  "email": "cliente@example.com",
  "business_id": "business-uuid", // ← CLAVE para multi-tenant
  "role": "customer", // customer, staff, admin
  "iat": 1234567890,
  "exp": 1234567890
}
```

### Flujo de Login

1. **Cliente se registra/login**
   - **Registro**: Debe especificar el `business_code` de la agencia
   - **Login**: El sistema detecta automáticamente la agencia del usuario por email/teléfono
   - JWT incluye `business_id` automáticamente

2. **Todas las requests incluyen JWT**
   - El backend extrae `business_id` del JWT
   - Filtra automáticamente todos los queries

3. **No se puede acceder a datos de otra agencia**
   - Incluso si se intenta cambiar el `business_id` en el request
   - El guard verifica que coincida con el JWT

## 🎯 Casos de Uso Específicos

### 1. Cliente se Registra

```typescript
POST /auth/register
{
  "business_code": "maria-salon",  // Código amigable de la agencia
  "email": "cliente@example.com",
  "phone": "+1234567890",
  "name": "Juan Pérez",
  "password": "secure123"
}
```

**Sistema implementado:**
- ✅ **Código único por agencia**: Cada agencia tiene un `code` único (ej: "maria-salon")
- ✅ **Búsqueda de agencia**: `GET /auth/business/:code` para validar el código antes del registro
- ✅ **Detección automática en login**: El sistema detecta automáticamente la agencia del usuario por email/teléfono

### 2. Búsqueda de Agencias

Los clientes pueden buscar agencias por código:

```
GET /auth/business/:code  // Ej: GET /auth/business/maria-salon
```

Retorna información de la agencia si existe, útil para validar el código antes del registro.

### 3. Subdominios (Opcional pero Recomendado)

```
maria-salon.beautystyle.app  → Business ID se detecta del subdominio
rosa-belleza.beautystyle.app → Business ID se detecta del subdominio
```

**Ventajas:**
- Mejor UX (URLs personalizadas)
- Más fácil de recordar
- Mejor SEO
- Aislamiento visual

## 🔍 Queries con Aislamiento

### Ejemplo: Obtener Citas

```typescript
// ❌ MAL - Sin filtro
async getAppointments() {
  return this.appointmentRepository.find();
}

// ✅ BIEN - Con filtro de business_id
async getAppointments(businessId: string) {
  return this.appointmentRepository.find({
    where: { business_id: businessId }
  });
}

// ✅ MEJOR - Con relaciones y filtros
async getAppointments(businessId: string, date?: Date) {
  return this.appointmentRepository.find({
    where: {
      business_id: businessId,
      ...(date && { date: date })
    },
    relations: ['user', 'staff', 'services']
  });
}
```

## 🛡️ Validaciones Críticas

### 1. Al Crear un Recurso

```typescript
async createService(dto: CreateServiceDto, businessId: string) {
  // Asegurar que business_id viene del JWT, no del DTO
  return this.serviceRepository.save({
    ...dto,
    business_id: businessId // Del JWT, no del DTO
  });
}
```

### 2. Al Actualizar un Recurso

```typescript
async updateService(id: string, dto: UpdateServiceDto, businessId: string) {
  // Verificar que el servicio pertenezca a la agencia
  const service = await this.serviceRepository.findOne({
    where: { id, business_id: businessId }
  });
  
  if (!service) {
    throw new NotFoundException('Service not found');
  }
  
  return this.serviceRepository.save({ ...service, ...dto });
}
```

### 3. Al Eliminar un Recurso

```typescript
async deleteService(id: string, businessId: string) {
  // Soft delete o hard delete, pero siempre verificar business_id
  const result = await this.serviceRepository.delete({
    id,
    business_id: businessId
  });
  
  if (result.affected === 0) {
    throw new NotFoundException('Service not found');
  }
}
```

## 📊 Consideraciones de Performance

### Índices en PostgreSQL

```sql
-- Índices críticos para multi-tenant
CREATE INDEX idx_appointments_business_date ON appointments(business_id, date);
CREATE INDEX idx_services_business ON services(business_id);
CREATE INDEX idx_staff_business ON staff(business_id);
CREATE INDEX idx_users_business ON users(business_id);
```

### Paginación

Siempre usar paginación en listados:

```typescript
async getServices(businessId: string, page: number, limit: number) {
  const [data, total] = await this.serviceRepository.findAndCount({
    where: { business_id: businessId },
    skip: (page - 1) * limit,
    take: limit
  });
  
  return {
    data,
    meta: {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit)
    }
  };
}
```

## 🔄 Migración de Datos

Si en el futuro necesitas migrar datos entre agencias:

```typescript
// ⚠️ Solo para casos especiales (fusión, etc.)
async migrateUserToBusiness(userId: string, newBusinessId: string) {
  // Verificar permisos de super admin
  // Migrar usuario y todas sus citas
  // Actualizar relaciones
}
```

## ✅ Checklist de Implementación Multi-Tenant

- [ ] Todas las tablas principales tienen `business_id`
- [ ] JWT incluye `business_id` en el payload
- [ ] Guards verifican `business_id` en cada request
- [ ] Repositories filtran automáticamente por `business_id`
- [ ] No se puede crear/actualizar con `business_id` diferente al JWT
- [ ] Índices en `business_id` para performance
- [ ] Tests que verifiquen aislamiento de datos
- [ ] Documentación de cómo registrar nueva agencia

## 🎯 Ventajas del Multi-Tenant

1. **Escalabilidad**: Un solo código base para todas las agencias
2. **Mantenimiento**: Actualizaciones se aplican a todas
3. **Costos**: Infraestructura compartida
4. **Analytics**: Puedes ver métricas agregadas (opcional, con privacidad)

## ⚠️ Desventajas y Consideraciones

1. **Aislamiento crítico**: Un bug puede afectar a todas las agencias
2. **Performance**: Queries deben ser eficientes con índices
3. **Customización**: Más difícil personalizar por agencia
4. **Compliance**: GDPR, etc. - cada agencia es responsable de sus datos

---

**Conclusión**: El sistema está bien diseñado para multi-tenant. Solo asegúrate de:
1. ✅ Siempre filtrar por `business_id`
2. ✅ Validar en cada operación
3. ✅ Usar índices en `business_id`
4. ✅ Tests de aislamiento

