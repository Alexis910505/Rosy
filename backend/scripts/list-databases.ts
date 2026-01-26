import * as dotenv from 'dotenv';
import { Client } from 'pg';

// Cargar variables de entorno desde .env
dotenv.config({ path: '.env' });

async function listDatabases() {
  // Conectar a la base de datos 'postgres' por defecto para listar todas las bases de datos
  const client = new Client({
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    user: process.env.DB_USERNAME || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    database: 'postgres', // Conectar a 'postgres' para listar todas las bases de datos
  });

  try {
    await client.connect();
    console.log('✅ Conectado a PostgreSQL\n');

    // Listar todas las bases de datos
    const result = await client.query(`
      SELECT 
        datname as "Nombre de Base de Datos",
        pg_size_pretty(pg_database_size(datname)) as "Tamaño",
        datcollate as "Collation",
        datctype as "CType"
      FROM pg_database
      WHERE datistemplate = false
      ORDER BY datname
    `);

    console.log('═══════════════════════════════════════════════════════════');
    console.log('🗄️  BASES DE DATOS EN POSTGRESQL');
    console.log('═══════════════════════════════════════════════════════════\n');

    if (result.rows.length === 0) {
      console.log('No se encontraron bases de datos.\n');
    } else {
      result.rows.forEach((db, index) => {
        console.log(`${index + 1}. ${db['Nombre de Base de Datos']}`);
        console.log(`   Tamaño: ${db['Tamaño']}`);
        console.log(`   Collation: ${db['Collation']}`);
        console.log(`   CType: ${db['CType']}`);
        console.log('');
      });
    }

    console.log('═══════════════════════════════════════════════════════════');
    console.log(`📊 RESUMEN`);
    console.log('═══════════════════════════════════════════════════════════');
    console.log(`Total de Bases de Datos: ${result.rows.length}`);

    // Verificar si existe la base de datos configurada
    const configuredDb = process.env.DB_DATABASE || 'beautystyle_db';
    const dbExists = result.rows.some((db) => db['Nombre de Base de Datos'] === configuredDb);
    
    console.log(`\nBase de datos configurada (${configuredDb}): ${dbExists ? '✅ Existe' : '❌ No existe'}`);

    await client.end();
  } catch (error) {
    console.error('❌ Error:', error);
    if (client) await client.end();
    process.exit(1);
  }
}

listDatabases();

