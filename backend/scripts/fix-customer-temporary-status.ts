import * as dotenv from 'dotenv';
import { Client } from 'pg';

// Cargar variables de entorno desde .env
dotenv.config({ path: '.env' });

async function fixCustomerTemporaryStatus() {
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

    // Clientes que se registraron desde la app móvil (is_temporary = false)
    const customersFromApp = [
      'alexisgongorasmith@gmail.com',
      // Agregar aquí otros emails de clientes que se registraron desde la app
    ];

    console.log('═══════════════════════════════════════════════════════════');
    console.log('🔧 CORRIGIENDO ESTADO DE CLIENTES');
    console.log('═══════════════════════════════════════════════════════════\n');

    await client.query('BEGIN');

    // Marcar clientes de la app como registrados (is_temporary = false)
    for (const email of customersFromApp) {
      const result = await client.query(
        `UPDATE users 
         SET is_temporary = false 
         WHERE role = 'customer' 
         AND email = $1 
         RETURNING id, name, email`,
        [email]
      );

      if (result.rows.length > 0) {
        console.log(`✅ ${result.rows[0].name} (${result.rows[0].email}) → Registrado desde app`);
      } else {
        console.log(`⚠️  No se encontró cliente con email: ${email}`);
      }
    }

    await client.query('COMMIT');

    // Verificar los resultados
    console.log('\n═══════════════════════════════════════════════════════════');
    console.log('📊 ESTADO ACTUAL DE CLIENTES');
    console.log('═══════════════════════════════════════════════════════════\n');

    const result = await client.query(`
      SELECT 
        name,
        email,
        is_temporary,
        CASE 
          WHEN is_temporary THEN 'Temporal (creado desde backoffice)'
          ELSE 'Registrado (desde app móvil)'
        END as tipo
      FROM users
      WHERE role = 'customer'
      ORDER BY name;
    `);

    console.log('Clientes:');
    result.rows.forEach((row) => {
      const badge = row.is_temporary ? '🟠 Temporal' : '🔵 Registrado';
      console.log(`  ${badge} - ${row.name} (${row.email || 'sin email'})`);
    });

    console.log('\n✅ Proceso completado exitosamente\n');
  } catch (error: any) {
    console.error('❌ Error ejecutando la corrección:', error.message);
    await client.query('ROLLBACK');
    process.exit(1);
  } finally {
    await client.end();
  }
}

fixCustomerTemporaryStatus();
