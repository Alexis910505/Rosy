import * as dotenv from 'dotenv';
import { Client } from 'pg';

// Cargar variables de entorno desde .env
dotenv.config({ path: '.env' });

async function showUsersSchema() {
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

    // Obtener estructura de la tabla users
    const columnsResult = await client.query(`
      SELECT 
        column_name,
        data_type,
        character_maximum_length,
        is_nullable,
        column_default
      FROM information_schema.columns
      WHERE table_schema = 'public' 
      AND table_name = 'users'
      ORDER BY ordinal_position
    `);

    // Obtener índices
    const indexesResult = await client.query(`
      SELECT 
        indexname,
        indexdef
      FROM pg_indexes
      WHERE schemaname = 'public' 
      AND tablename = 'users'
    `);

    // Obtener restricciones (constraints)
    const constraintsResult = await client.query(`
      SELECT
        conname as constraint_name,
        contype as constraint_type,
        pg_get_constraintdef(oid) as constraint_definition
      FROM pg_constraint
      WHERE conrelid = 'users'::regclass
    `);

    // Verificar si existe la tabla staff
    const staffExistsResult = await client.query(`
      SELECT EXISTS (
        SELECT FROM information_schema.tables 
        WHERE table_schema = 'public' 
        AND table_name = 'staff'
      )
    `);

    const staffExists = staffExistsResult.rows[0].exists;

    console.log('═══════════════════════════════════════════════════════════');
    console.log('📊 ESTRUCTURA DE LA TABLA USERS');
    console.log('═══════════════════════════════════════════════════════════\n');

    if (columnsResult.rows.length === 0) {
      console.log('❌ La tabla users no existe.\n');
    } else {
      console.log('📋 COLUMNAS:\n');
      columnsResult.rows.forEach((col, index) => {
        const nullable = col.is_nullable === 'YES' ? '(NULL)' : '(NOT NULL)';
        const length = col.character_maximum_length ? `(${col.character_maximum_length})` : '';
        const defaultVal = col.column_default ? ` DEFAULT ${col.column_default}` : '';
        
        console.log(`${index + 1}. ${col.column_name}`);
        console.log(`   Tipo: ${col.data_type}${length} ${nullable}${defaultVal}`);
        console.log('');
      });

      console.log('🔍 ÍNDICES:\n');
      if (indexesResult.rows.length === 0) {
        console.log('   No hay índices definidos.\n');
      } else {
        indexesResult.rows.forEach((idx, index) => {
          console.log(`${index + 1}. ${idx.indexname}`);
          console.log(`   ${idx.indexdef}`);
          console.log('');
        });
      }

      console.log('🔒 RESTRICCIONES (CONSTRAINTS):\n');
      if (constraintsResult.rows.length === 0) {
        console.log('   No hay restricciones definidas.\n');
      } else {
        constraintsResult.rows.forEach((constraint, index) => {
          const typeName = constraint.constraint_type === 'p' ? 'PRIMARY KEY' :
                           constraint.constraint_type === 'u' ? 'UNIQUE' :
                           constraint.constraint_type === 'f' ? 'FOREIGN KEY' :
                           constraint.constraint_type === 'c' ? 'CHECK' : 'OTRO';
          console.log(`${index + 1}. ${constraint.constraint_name} (${typeName})`);
          console.log(`   ${constraint.constraint_definition}`);
          console.log('');
        });
      }
    }

    // Verificar estado de la tabla staff
    console.log('═══════════════════════════════════════════════════════════');
    console.log('📋 ESTADO DE LA TABLA STAFF');
    console.log('═══════════════════════════════════════════════════════════\n');
    
    if (staffExists) {
      console.log('⚠️  La tabla STAFF todavía existe.');
      console.log('   Esto significa que la migración aún no se ha ejecutado.\n');
      
      // Contar registros en staff
      const staffCountResult = await client.query('SELECT COUNT(*) as count FROM staff');
      const staffCount = staffCountResult.rows[0].count;
      console.log(`   Registros en staff: ${staffCount}`);
    } else {
      console.log('✅ La tabla STAFF ya fue eliminada.');
      console.log('   La migración se ejecutó correctamente.\n');
    }

    // Contar usuarios por rol
    const usersByRoleResult = await client.query(`
      SELECT 
        role,
        COUNT(*) as count,
        COUNT(CASE WHEN business_id IS NULL THEN 1 END) as sin_business,
        COUNT(CASE WHEN business_id IS NOT NULL THEN 1 END) as con_business
      FROM users
      GROUP BY role
      ORDER BY role
    `);

    console.log('═══════════════════════════════════════════════════════════');
    console.log('👥 USUARIOS POR ROL');
    console.log('═══════════════════════════════════════════════════════════\n');
    
    if (usersByRoleResult.rows.length === 0) {
      console.log('No hay usuarios registrados.\n');
    } else {
      usersByRoleResult.rows.forEach((row) => {
        console.log(`📌 Rol: ${row.role}`);
        console.log(`   Total: ${row.count}`);
        console.log(`   Con business_id: ${row.con_business}`);
        console.log(`   Sin business_id: ${row.sin_business}`);
        console.log('');
      });
    }

    // Mostrar algunos ejemplos de usuarios
    const sampleUsersResult = await client.query(`
      SELECT 
        id,
        email,
        name,
        role,
        business_id,
        photo_url IS NOT NULL as tiene_foto,
        is_active,
        created_at
      FROM users
      ORDER BY created_at DESC
      LIMIT 5
    `);

    console.log('═══════════════════════════════════════════════════════════');
    console.log('👤 EJEMPLOS DE USUARIOS (últimos 5)');
    console.log('═══════════════════════════════════════════════════════════\n');
    
    if (sampleUsersResult.rows.length === 0) {
      console.log('No hay usuarios registrados.\n');
    } else {
      sampleUsersResult.rows.forEach((user, index) => {
        console.log(`${index + 1}. ${user.name}`);
        console.log(`   Email: ${user.email || 'N/A'}`);
        console.log(`   Rol: ${user.role}`);
        console.log(`   Business ID: ${user.business_id || 'NULL (super_admin)'}`);
        console.log(`   Foto: ${user.tiene_foto ? '✅' : '❌'}`);
        console.log(`   Activo: ${user.is_active ? '✅' : '❌'}`);
        console.log(`   Creado: ${user.created_at}`);
        console.log('');
      });
    }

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

showUsersSchema();

