import { IsEmail, IsString, MinLength, IsOptional, ValidateIf } from 'class-validator';

export class LoginDto {
  @ValidateIf((o) => !o.phone || o.email)
  @IsEmail({}, { message: 'El email debe ser válido' })
  @IsOptional()
  email?: string;

  @ValidateIf((o) => !o.email || o.phone)
  @IsString({ message: 'El teléfono debe ser una cadena de texto' })
  @IsOptional()
  phone?: string;

  @IsString({ message: 'La contraseña es requerida' })
  @MinLength(6, { message: 'La contraseña debe tener al menos 6 caracteres' })
  password: string;

  // business_id ya no es necesario - se detecta automáticamente desde el usuario
}

