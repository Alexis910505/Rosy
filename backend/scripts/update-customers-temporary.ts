import * as dotenv from 'dotenv';
import { Client } from 'pg';
import * as fs from 'fs';
import * as path from 'path';

// Cargar variables de entorno desde .env
dotenv.config({ path: '.env' });

async function updateCustomersAsTemporary() {
  const client = new Client({
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    user: process.env.DB_USERNAME || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    database: process.env.DB_DATABASE || 'rosy_db',
  });

  try {
    await client.connect();
    console.log('✅ Conectado a la base de datos\n');

    // Leer el archivo SQL
    const migrationPath = path.join(__dirname, '../migrations/005_mark_existing_customers_as_temporary.sql');
    const sql = fs.readFileSync(migrationPath, 'utf8');

    console.log('═══════════════════════════════════════════════════════════');
    console.log('🚀 ACTUALIZANDO CLIENTES EXISTENTES COMO TEMPORALES');
    console.log('═══════════════════════════════════════════════════════════\n');

    // Ejecutar el SQL completo en una transacción
    try {
      await client.query('BEGIN');
      await client.query(sql);
      await client.query('COMMIT');
      
      console.log('✅ Clientes actualizados exitosamente\n');
    } catch (error: any) {
      await client.query('ROLLBACK');
      throw error;
    }

    // Verificar los resultados
    console.log('\n═══════════════════════════════════════════════════════════');
    console.log('📊 VERIFICACIÓN: Clientes temporales vs registrados');
    console.log('═══════════════════════════════════════════════════════════\n');

    const result = await client.query(`
      SELECT 
        is_temporary,
        COUNT(*) as total
      FROM users
      WHERE role = 'customer'
      GROUP BY is_temporary
      ORDER BY is_temporary;
    `);

    console.log('Resultados:');
    result.rows.forEach((row) => {
      const tipo = row.is_temporary ? 'Temporal (creado desde backoffice)' : 'Registrado (desde app móvil)';
      console.log(`  ${tipo}: ${row.total} clientes`);
    });

    console.log('\n✅ Proceso completado exitosamente\n');
  } catch (error: any) {
    console.error('❌ Error ejecutando la actualización:', error.message);
    process.exit(1);
  } finally {
    await client.end();
  }
}

updateCustomersAsTemporary();
