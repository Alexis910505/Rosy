import * as dotenv from 'dotenv';
import { Client } from 'pg';

// Cargar variables de entorno desde .env
dotenv.config({ path: '.env' });

async function listAllUsers() {
  const client = new Client({
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    user: process.env.DB_USERNAME || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    database: process.env.DB_DATABASE || 'beautystyle_db',
  });

  try {
    await client.connect();
    console.log('✅ Conectado a la base de datos\n');

    // Obtener todos los usuarios (customers, super_admin)
    const usersResult = await client.query(`
      SELECT id, email, phone, name, role, business_id, is_active, created_at
      FROM users
      ORDER BY 
        CASE WHEN role = 'super_admin' THEN 0 ELSE 1 END,
        created_at DESC
    `);
    const users = usersResult.rows;

    // Obtener todos los staff
    const staffResult = await client.query(`
      SELECT id, email, phone, name, role, business_id, is_active, created_at
      FROM staff
      ORDER BY created_at DESC
    `);
    const staff = staffResult.rows;

    console.log('═══════════════════════════════════════════════════════════');
    console.log('👥 USUARIOS (Users Table)');
    console.log('═══════════════════════════════════════════════════════════\n');
    
    if (users.length === 0) {
      console.log('No hay usuarios registrados.\n');
    } else {
      users.forEach((user, index) => {
        const isSuperAdmin = user.role === 'super_admin';
        console.log(`${index + 1}. ${user.name} ${isSuperAdmin ? '🔑' : ''}`);
        console.log(`   Email: ${user.email || 'N/A'}`);
        console.log(`   Teléfono: ${user.phone || 'N/A'}`);
        console.log(`   Rol: ${user.role} ${isSuperAdmin ? '(SIN Business ID requerido)' : ''}`);
        if (isSuperAdmin) {
          console.log(`   Business ID: NULL ✅ (Correcto - super_admin no requiere business_id)`);
        } else {
          console.log(`   Business ID: ${user.business_id || '❌ FALTA (debe tener business_id)'}`);
        }
        console.log(`   Activo: ${user.is_active ? '✅' : '❌'}`);
        console.log(`   Creado: ${user.created_at}`);
        console.log('');
      });
    }

    console.log('═══════════════════════════════════════════════════════════');
    console.log('👨‍💼 EMPLEADOS (Staff Table)');
    console.log('═══════════════════════════════════════════════════════════\n');
    
    if (staff.length === 0) {
      console.log('No hay empleados registrados.\n');
    } else {
      staff.forEach((staffMember, index) => {
        console.log(`${index + 1}. ${staffMember.name}`);
        console.log(`   Email: ${staffMember.email || 'N/A'}`);
        console.log(`   Teléfono: ${staffMember.phone || 'N/A'}`);
        console.log(`   Rol: ${staffMember.role || 'employee'}`);
        console.log(`   Business ID: ${staffMember.business_id || 'N/A'}`);
        console.log(`   Activo: ${staffMember.is_active ? '✅' : '❌'}`);
        console.log(`   Creado: ${staffMember.created_at}`);
        console.log('');
      });
    }

    console.log('═══════════════════════════════════════════════════════════');
    console.log(`📊 RESUMEN`);
    console.log('═══════════════════════════════════════════════════════════');
    console.log(`Total Usuarios: ${users.length}`);
    console.log(`Total Empleados: ${staff.length}`);
    console.log(`Total Registros: ${users.length + staff.length}`);
    
    // Resumen por roles
    const userRoles = users.reduce((acc, user) => {
      acc[user.role] = (acc[user.role] || 0) + 1;
      return acc;
    }, {} as Record<string, number>);
    
    const staffRoles = staff.reduce((acc, s) => {
      const role = s.role || 'employee';
      acc[role] = (acc[role] || 0) + 1;
      return acc;
    }, {} as Record<string, number>);
    
    console.log('\n📋 Usuarios por rol:');
    Object.entries(userRoles).forEach(([role, count]) => {
      console.log(`   ${role}: ${count}`);
    });
    
    console.log('\n📋 Empleados por rol:');
    Object.entries(staffRoles).forEach(([role, count]) => {
      console.log(`   ${role}: ${count}`);
    });

    await client.end();
  } catch (error) {
    console.error('❌ Error:', error);
    if (client) await client.end();
    process.exit(1);
  }
}

listAllUsers();

