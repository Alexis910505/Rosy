import * as dotenv from 'dotenv';
import { Client } from 'pg';
import * as fs from 'fs';
import * as path from 'path';

// Cargar variables de entorno desde .env
dotenv.config({ path: '.env' });

async function runMigration() {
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

    // Leer el archivo SQL
    const migrationPath = path.join(__dirname, '../migrations/003_unify_users_staff.sql');
    const sql = fs.readFileSync(migrationPath, 'utf8');

    console.log('═══════════════════════════════════════════════════════════');
    console.log('🚀 EJECUTANDO MIGRACIÓN: Unificar users y staff');
    console.log('═══════════════════════════════════════════════════════════\n');

    // Ejecutar el SQL completo en una transacción
    try {
      await client.query('BEGIN');
      
      // Dividir el SQL en bloques (separados por líneas vacías o comentarios de sección)
      // Ejecutar todo el SQL de una vez, excepto la parte de verificación
      const sqlToExecute = sql
        .split('-- Verificación')[0] // Remover la parte de verificación
        .trim();
      
      await client.query(sqlToExecute);
      await client.query('COMMIT');
      
      console.log('✅ Migración SQL ejecutada exitosamente\n');
    } catch (error: any) {
      await client.query('ROLLBACK');
      throw error;
    }

    // Ejecutar la verificación
    console.log('\n═══════════════════════════════════════════════════════════');
    console.log('📊 VERIFICACIÓN POST-MIGRACIÓN');
    console.log('═══════════════════════════════════════════════════════════\n');

    const verificationResult = await client.query(`
      SELECT 
        'Usuarios totales' as tipo,
        COUNT(*)::text as cantidad
      FROM users
      UNION ALL
      SELECT 
        'Por rol: ' || role,
        COUNT(*)::text
      FROM users
      GROUP BY role
      ORDER BY tipo
    `);

    verificationResult.rows.forEach((row) => {
      console.log(`${row.tipo}: ${row.cantidad}`);
    });

    // Verificar si staff fue eliminada
    const staffExistsResult = await client.query(`
      SELECT EXISTS (
        SELECT FROM information_schema.tables 
        WHERE table_schema = 'public' 
        AND table_name = 'staff'
      )
    `);

    console.log(`\nTabla staff eliminada: ${!staffExistsResult.rows[0].exists ? '✅' : '❌'}`);

    // Mostrar usuarios migrados
    const usersResult = await client.query(`
      SELECT id, email, name, role, business_id, photo_url IS NOT NULL as tiene_foto
      FROM users
      ORDER BY created_at DESC
    `);

    console.log('\n═══════════════════════════════════════════════════════════');
    console.log('👥 USUARIOS EN LA BASE DE DATOS');
    console.log('═══════════════════════════════════════════════════════════\n');

    usersResult.rows.forEach((user, index) => {
      console.log(`${index + 1}. ${user.name}`);
      console.log(`   Email: ${user.email || 'N/A'}`);
      console.log(`   Rol: ${user.role}`);
      console.log(`   Business ID: ${user.business_id || 'NULL (super_admin)'}`);
      console.log(`   Foto: ${user.tiene_foto ? '✅' : '❌'}`);
      console.log('');
    });

    console.log('✅ Migración completada exitosamente!\n');

    await client.end();
  } catch (error: any) {
    console.error('❌ Error durante la migración:', error.message);
    console.error(error);
    if (client) await client.end();
    process.exit(1);
  }
}

runMigration();

