import * as dotenv from 'dotenv';
import { Client } from 'pg';

dotenv.config({ path: '.env' });

async function checkSchema() {
  const client = new Client({
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    user: process.env.DB_USERNAME || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    database: process.env.DB_DATABASE || 'beautystyle_db',
  });

  try {
    await client.connect();
    
    // Verificar columnas de appointments
    const appointmentsCols = await client.query(`
      SELECT column_name, data_type
      FROM information_schema.columns
      WHERE table_name = 'appointments'
      AND column_name IN ('staff_id', 'provider_user_id', 'user_id')
    `);
    
    console.log('Columnas en appointments:', appointmentsCols.rows);
    
    // Verificar columnas de working_hours
    const workingHoursCols = await client.query(`
      SELECT column_name, data_type
      FROM information_schema.columns
      WHERE table_name = 'working_hours'
      AND column_name IN ('staff_id', 'user_id')
    `);
    
    console.log('Columnas en working_hours:', workingHoursCols.rows);
    
    // Verificar columnas de time_offs
    const timeOffsCols = await client.query(`
      SELECT column_name, data_type
      FROM information_schema.columns
      WHERE table_name = 'time_offs'
      AND column_name IN ('staff_id', 'user_id')
    `);
    
    console.log('Columnas en time_offs:', timeOffsCols.rows);
    
    // Verificar columnas de staff_services
    const staffServicesCols = await client.query(`
      SELECT column_name, data_type
      FROM information_schema.columns
      WHERE table_name = 'staff_services'
      AND column_name IN ('staff_id', 'user_id')
    `);
    
    console.log('Columnas en staff_services:', staffServicesCols.rows);
    
    await client.end();
  } catch (error) {
    console.error('Error:', error);
    if (client) await client.end();
  }
}

checkSchema();

