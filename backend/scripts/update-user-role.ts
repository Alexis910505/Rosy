import { NestFactory } from '@nestjs/core';
import { AppModule } from '../src/app.module';
import { DataSource } from 'typeorm';

async function bootstrap() {
  const app = await NestFactory.createApplicationContext(AppModule);
  const dataSource = app.get(DataSource);

  // Verificar conexión a la base de datos
  try {
    await dataSource.query('SELECT 1');
    console.log('✅ Conexión a la base de datos establecida');
  } catch (error: any) {
    console.error('❌ Error de conexión a la base de datos:', error.message);
    await app.close();
    process.exit(1);
  }

  const email = process.argv[2];
  const role = process.argv[3];

  if (!email || !role) {
    console.error('\n❌ Uso: npm run update-user-role <email> <role>');
    console.error('   Ejemplo: npm run update-user-role secretaria@rosy.com moderator');
    console.error('\n   Roles válidos: customer, super_admin, admin, moderator, employee');
    await app.close();
    process.exit(1);
  }

  const validRoles = ['customer', 'super_admin', 'admin', 'moderator', 'employee'];
  if (!validRoles.includes(role)) {
    console.error(`\n❌ Rol inválido: ${role}`);
    console.error(`   Roles válidos: ${validRoles.join(', ')}`);
    await app.close();
    process.exit(1);
  }

  try {
    // Buscar el usuario por email
    const user = await dataSource
      .getRepository('users')
      .createQueryBuilder('user')
      .where('user.email = :email', { email })
      .getOne();

    if (!user) {
      console.error(`\n❌ Usuario con email "${email}" no encontrado`);
      await app.close();
      process.exit(1);
    }

    // Actualizar el rol
    await dataSource
      .getRepository('users')
      .createQueryBuilder()
      .update('users')
      .set({ role })
      .where('email = :email', { email })
      .execute();

    console.log('\n✅ Rol actualizado exitosamente:');
    console.log(`   Email: ${email}`);
    console.log(`   Rol anterior: ${user.role}`);
    console.log(`   Rol nuevo: ${role}`);
    console.log(`   ID: ${user.id}`);
    console.log('\n🎉 El usuario puede iniciar sesión con el nuevo rol');
  } catch (error: any) {
    console.error('\n❌ Error al actualizar el rol:', error.message);
    console.error(error);
  } finally {
    await app.close();
  }
}

bootstrap();

