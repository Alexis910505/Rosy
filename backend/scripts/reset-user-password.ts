import { NestFactory } from '@nestjs/core';
import { AppModule } from '../src/app.module';
import { DataSource } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { User } from '../src/entities/user.entity';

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
  const newPassword = process.argv[3] || 'password123';

  if (!email) {
    console.error('❌ Debes proporcionar el email del usuario');
    console.error('Uso: npm run reset-password <email> [nueva_contraseña]');
    console.error('Ejemplo: npm run reset-password ailyn@rosy.com nuevaPass123');
    await app.close();
    process.exit(1);
  }

  try {
    const userRepository = dataSource.getRepository(User);
    
    // Buscar usuario por email
    const user = await userRepository.findOne({
      where: { email },
    });

    if (!user) {
      console.error(`❌ No se encontró ningún usuario con el email: ${email}`);
      await app.close();
      process.exit(1);
    }

    // Hashear la nueva contraseña
    const saltRounds = 10;
    const passwordHash = await bcrypt.hash(newPassword, saltRounds);

    // Actualizar la contraseña
    user.password_hash = passwordHash;
    await userRepository.save(user);

    console.log('\n✅ Contraseña actualizada exitosamente');
    console.log(`   Email: ${user.email}`);
    console.log(`   Nombre: ${user.name}`);
    console.log(`   Rol: ${user.role}`);
    console.log(`   Nueva contraseña: ${newPassword}`);
    console.log('\n🎉 Ya puedes iniciar sesión con la nueva contraseña');
  } catch (error: any) {
    console.error('\n❌ Error al resetear la contraseña:', error.message);
  } finally {
    await app.close();
  }
}

bootstrap();

