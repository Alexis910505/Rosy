import { DataSource } from 'typeorm';
import * as dotenv from 'dotenv';
import { Service } from '../src/entities/service.entity';
import { Appointment } from '../src/entities/appointment.entity';
import { User } from '../src/entities/user.entity';
import { Business } from '../src/entities/business.entity';
import { Location } from '../src/entities/location.entity';

dotenv.config();

async function diagnose() {
  const dataSource = new DataSource({
    type: 'postgres',
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT) || 5432,
    username: process.env.DB_USERNAME || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    database: process.env.DB_DATABASE || 'beautystyle_db',
    entities: [__dirname + '/../src/**/*.entity{.ts,.js}'],
    synchronize: false,
  });

  await dataSource.initialize();

  console.log('🔍 Diagnóstico de datos en la base de datos\n');

  // 1. Verificar businesses
  const businesses = await dataSource.getRepository(Business).find();
  console.log(`📊 Total de businesses: ${businesses.length}`);
  businesses.forEach(b => {
    console.log(`  - ${b.name} (ID: ${b.id}, Code: ${b.code})`);
  });
  console.log('');

  // 2. Verificar usuarios
  const users = await dataSource.getRepository(User).find({
    select: ['id', 'name', 'email', 'role', 'business_id', 'is_active'],
  });
  console.log(`👥 Total de usuarios: ${users.length}`);
  users.forEach(u => {
    console.log(`  - ${u.name} (${u.role}) - business_id: ${u.business_id || 'NULL'}`);
  });
  console.log('');

  // 3. Verificar servicios
  const services = await dataSource.getRepository(Service).find({
    select: ['id', 'name', 'business_id', 'is_active', 'price'],
  });
  console.log(`🛍️  Total de servicios: ${services.length}`);
  const servicesByBusiness: Record<string, { total: number; active: number; inactive: number }> = {};
  services.forEach(s => {
    const key = s.business_id || 'NULL';
    if (!servicesByBusiness[key]) {
      servicesByBusiness[key] = { total: 0, active: 0, inactive: 0 };
    }
    servicesByBusiness[key].total++;
    if (s.is_active) {
      servicesByBusiness[key].active++;
    } else {
      servicesByBusiness[key].inactive++;
    }
    if (services.length <= 20) {
      console.log(`  - ${s.name} - business_id: ${s.business_id || 'NULL'} - activo: ${s.is_active}`);
    }
  });
  console.log('  Distribución por business_id:');
  Object.entries(servicesByBusiness).forEach(([businessId, stats]) => {
    console.log(`    - business_id ${businessId}: ${stats.total} servicios (${stats.active} activos, ${stats.inactive} inactivos)`);
  });
  console.log('');

  // 4. Verificar citas
  const appointments = await dataSource.getRepository(Appointment).find({
    select: ['id', 'date', 'start_time', 'business_id', 'user_id', 'provider_user_id', 'status'],
    take: 50,
  });
  console.log(`📅 Total de citas (mostrando primeras 50): ${appointments.length}`);
  const appointmentsByBusiness: Record<string, number> = {};
  appointments.forEach(a => {
    const key = a.business_id || 'NULL';
    appointmentsByBusiness[key] = (appointmentsByBusiness[key] || 0) + 1;
    if (appointments.length <= 10) {
      console.log(`  - Cita ${a.id} - fecha: ${a.date} - business_id: ${a.business_id || 'NULL'} - status: ${a.status}`);
    }
  });
  console.log('  Distribución por business_id:');
  Object.entries(appointmentsByBusiness).forEach(([businessId, count]) => {
    console.log(`    - business_id ${businessId}: ${count} citas`);
  });
  console.log('');

  // 5. Verificar coincidencias
  console.log('🔗 Verificación de coincidencias:');
  users.forEach(u => {
    if (u.business_id) {
      const userServices = services.filter(s => s.business_id === u.business_id);
      const userAppointments = appointments.filter(a => a.business_id === u.business_id);
      console.log(`  Usuario ${u.name} (business_id: ${u.business_id}):`);
      console.log(`    - Servicios: ${userServices.length}`);
      console.log(`    - Citas: ${userAppointments.length}`);
    }
  });

  await dataSource.destroy();
}

diagnose().catch(console.error);
