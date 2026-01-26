import * as dotenv from 'dotenv';
import { Client } from 'pg';

// Cargar variables de entorno desde .env
dotenv.config({ path: '.env' });

async function checkUserDatabase() {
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

    // Obtener el nombre de la base de datos actual
    const dbResult = await client.query('SELECT current_database() as db_name');
    const dbName = dbResult.rows[0].db_name;

    console.log('═══════════════════════════════════════════════════════════');
    console.log('🗄️  BASE DE DATOS ACTUAL');
    console.log('═══════════════════════════════════════════════════════════\n');
    console.log(`📦 Base de Datos: ${dbName}\n`);

    // Listar todas las tablas
    const tablesResult = await client.query(`
      SELECT table_name
      FROM information_schema.tables
      WHERE table_schema = 'public'
      ORDER BY table_name
    `);

    console.log('═══════════════════════════════════════════════════════════');
    console.log('📋 TABLAS EN LA BASE DE DATOS');
    console.log('═══════════════════════════════════════════════════════════\n');

    if (tablesResult.rows.length === 0) {
      console.log('No se encontraron tablas.\n');
    } else {
      tablesResult.rows.forEach((table, index) => {
        console.log(`${index + 1}. ${table.table_name}`);
      });
    }

    // Verificar si existen las tablas de usuarios
    console.log('\n═══════════════════════════════════════════════════════════');
    console.log('👥 TABLAS DE USUARIOS');
    console.log('═══════════════════════════════════════════════════════════\n');

    const userTables = ['users', 'staff'];
    for (const tableName of userTables) {
      const existsResult = await client.query(`
        SELECT EXISTS (
          SELECT FROM information_schema.tables 
          WHERE table_schema = 'public' 
          AND table_name = $1
        )
      `, [tableName]);

      if (existsResult.rows[0].exists) {
        // Contar registros
        const countResult = await client.query(`SELECT COUNT(*) as count FROM ${tableName}`);
        const count = countResult.rows[0].count;
        
        // Obtener estructura de la tabla
        const columnsResult = await client.query(`
          SELECT column_name, data_type, is_nullable
          FROM information_schema.columns
          WHERE table_name = $1
          ORDER BY ordinal_position
        `, [tableName]);

        console.log(`✅ ${tableName.toUpperCase()}`);
        console.log(`   Registros: ${count}`);
        console.log(`   Columnas:`);
        columnsResult.rows.forEach((col) => {
          const nullable = col.is_nullable === 'YES' ? '(nullable)' : '(NOT NULL)';
          console.log(`     - ${col.column_name}: ${col.data_type} ${nullable}`);
        });
        console.log('');
      } else {
        console.log(`❌ ${tableName.toUpperCase()} - No existe\n`);
      }
    }

    // Mostrar configuración
    console.log('═══════════════════════════════════════════════════════════');
    console.log('⚙️  CONFIGURACIÓN');
    console.log('═══════════════════════════════════════════════════════════\n');
    console.log(`DB_HOST: ${process.env.DB_HOST || 'localhost'}`);
    console.log(`DB_PORT: ${process.env.DB_PORT || '5432'}`);
    console.log(`DB_USERNAME: ${process.env.DB_USERNAME || 'postgres'}`);
    console.log(`DB_DATABASE: ${process.env.DB_DATABASE || 'beautystyle_db'}`);
    console.log(`Base de datos conectada: ${dbName}`);

    await client.end();
  } catch (error: any) {
    console.error('❌ Error:', error.message);
    if (error.code === '3D000') {
      console.error('\n💡 La base de datos no existe. Crea la base de datos primero.');
    }
    if (client) await client.end();
    process.exit(1);
  }
}

checkUserDatabase();

