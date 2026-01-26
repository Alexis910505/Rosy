import { NestFactory } from '@nestjs/core';
import { AppModule } from '../src/app.module';
import { AuthService } from '../src/auth/auth.service';
import { DataSource } from 'typeorm';

async function bootstrap() {
  const app = await NestFactory.createApplicationContext(AppModule);
  const authService = app.get(AuthService);
  const dataSource = app.get(DataSource);

  // Verificar conexión a la base de datos
  try {
    await dataSource.query('SELECT 1');
    console.log('✅ Conexión a la base de datos establecida');
  } catch (error: any) {
    console.error('❌ Error de conexión a la base de datos:', error.message);
    console.error('\n💡 Asegúrate de que:');
    console.error('   1. PostgreSQL esté corriendo');
    console.error('   2. La base de datos exista');
    console.error('   3. Las credenciales en .env sean correctas');
    console.error('   4. Las tablas estén creadas (ejecuta: backend/migrations/001_initial_schema.sql)');
    await app.close();
    process.exit(1);
  }

  const email = process.argv[2] || 'admin@beautystyle.com';
  const password = process.argv[3] || 'admin123';
  const name = process.argv[4] || 'Super Admin';

  try {
    const superAdmin = await authService.createSuperAdmin(email, password, name);
    console.log('\n✅ Super Admin creado exitosamente:');
    console.log(`   Email: ${superAdmin.email}`);
    console.log(`   Nombre: ${superAdmin.name}`);
    console.log(`   Rol: ${superAdmin.role}`);
    console.log(`   ID: ${superAdmin.id}`);
    console.log('\n🎉 Ya puedes iniciar sesión en el backoffice con estas credenciales');
  } catch (error: any) {
    console.error('\n❌ Error al crear Super Admin:', error.message);
    if (error.message.includes('does not exist')) {
      console.error('\n💡 Las tablas no existen. Ejecuta primero:');
      console.error('   psql -U tu_usuario -d tu_base_de_datos -f backend/migrations/001_initial_schema.sql');
    }
  } finally {
    await app.close();
  }
}

bootstrap();

