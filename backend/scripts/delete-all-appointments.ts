import { DataSource } from 'typeorm';
import { config } from 'dotenv';
import * as path from 'path';

config({ path: path.join(__dirname, '../.env') });

async function deleteAllAppointments() {
  const dataSource = new DataSource({
    type: 'postgres',
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    username: process.env.DB_USERNAME || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    database: process.env.DB_DATABASE || process.env.DB_NAME || 'postgres',
    entities: [__dirname + '/../src/entities/*.entity.ts'],
    synchronize: false,
  });

  try {
    await dataSource.initialize();
    console.log('Conectado a la base de datos');

    // Eliminar todas las relaciones de appointment_services primero
    await dataSource.query('DELETE FROM appointment_services');
    console.log('Eliminadas todas las relaciones de appointment_services');

    // Eliminar todas las citas
    const result = await dataSource.query('DELETE FROM appointments');
    console.log('Eliminadas todas las citas');

    console.log('✓ Todas las citas han sido eliminadas exitosamente');
  } catch (error) {
    console.error('Error al eliminar citas:', error);
    process.exit(1);
  } finally {
    await dataSource.destroy();
  }
}

deleteAllAppointments();
